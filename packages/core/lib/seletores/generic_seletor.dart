import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';
import 'i_seletor.dart';

/// Define o comportamento de seleção do [SeletorGenerico].
enum SeletorGenericoModo { unica, multipla }

/// Campo de seleção com chips + autocomplete em overlay para qualquer tipo [T].
///
/// Exemplo:
/// ```dart
/// SeletorGenerico<Cor>(
///   itens: cores,
///   itemLabel: (cor) => cor.nome,
///   itemKey: (cor) => cor.id,
///   modo: SeletorGenericoModo.multipla,
///   selecionadosIniciais: const [],
///   onChanged: (selecionadas) {
///     // usar lista selecionada
///   },
///   titulo: 'Cores',
///   hintText: 'Digite para buscar',
///   confirmarEmSeparadores: const [',', ';'],
/// )
/// ```
class SeletorGenerico<T> extends StatefulWidget {
  /// Lista total de itens disponíveis para seleção.
  final List<T> itens;

  /// Função usada para exibir o texto de cada item.
  final String Function(T item) itemLabel;

  /// Chave estável para comparação de itens.
  ///
  /// Se não for informada, o texto retornado por [itemLabel] é usado.
  final Object? Function(T item)? itemKey;

  /// Modo de seleção (única ou múltipla).
  final SeletorGenericoModo modo;

  /// Itens já selecionados ao renderizar o widget.
  final List<T> selecionadosIniciais;

  /// Callback disparado a cada alteração da lista de seleção.
  final ValueChanged<List<T>>? onChanged;

  /// Rótulo exibido acima do campo.
  final String titulo;

  /// Texto de dica exibido no input.
  final String hintText;

  /// Quantidade máxima de sugestões exibidas no overlay.
  final int maxSugestoes;

  /// Builder opcional para avatar/ícone do chip selecionado.
  final Widget Function(BuildContext context, T item)? chipAvatarBuilder;

  /// Builder opcional para o ícone à esquerda da sugestão.
  final Widget Function(BuildContext context, T item)? sugestaoLeadingBuilder;

  /// Builder opcional para o ícone à direita da sugestão.
  final Widget Function(BuildContext context, T item)? sugestaoTrailingBuilder;

  /// Separadores que confirmam a melhor sugestão ao digitar.
  ///
  /// Exemplo comum: [',', ';'].
  final List<String> confirmarEmSeparadores;

  final SelectData Function(T item) toSelectData;

  final bool onlyView;

  /// Callback opcional para abrir o cadastro de um novo item.
  final VoidCallback? onCadastrarPressed;

  /// Rótulo do botão de cadastro, exibido quando [onCadastrarPressed] é informado.
  final String cadastrarLabel;

  /// Callback opcional disparado a cada mudança no texto de busca.
  ///
  /// [itens] segue sendo filtrado localmente (substring) a cada digitação,
  /// mas quando a lista completa não está toda carregada no cliente (ex:
  /// só a primeira página de um cadastro grande), esse callback permite ao
  /// widget pai buscar mais itens no servidor com o texto digitado.
  final ValueChanged<String>? onBuscaChanged;

  /// Quando informada, o campo entra em estado de erro: borda vinho e a
  /// mensagem exibida abaixo do campo.
  final String? mensagemErro;

  const SeletorGenerico({
    super.key,
    required this.itens,
    required this.itemLabel,
    required this.toSelectData,
    this.itemKey,
    this.modo = SeletorGenericoModo.unica,
    this.selecionadosIniciais = const [],
    this.onChanged,
    this.titulo = 'Seleção',
    this.hintText = 'Digite para buscar',
    this.maxSugestoes = 5,
    this.chipAvatarBuilder,
    this.sugestaoLeadingBuilder,
    this.sugestaoTrailingBuilder,
    this.confirmarEmSeparadores = const [],
    this.onlyView = false,
    this.onCadastrarPressed,
    this.cadastrarLabel = 'Cadastrar novo',
    this.onBuscaChanged,
    this.mensagemErro,
  });

  @override
  State<SeletorGenerico<T>> createState() => _SeletorGenericoState<T>();
}

/// Nome do design system para [SeletorGenerico]. Mesma API, mesma classe --
/// só um alias para telas novas que seguem a nomenclatura `Siv*`.
typedef SivSeletor<T> = SeletorGenerico<T>;

class _SeletorGenericoState<T> extends State<SeletorGenerico<T>> {
  late List<T> _selecionados;
  late final TextEditingController _buscaController;
  late final FocusNode _buscaFocusNode;
  StreamSubscription<List<SelectData>>? _setDataSubscription;

  final LayerLink _fieldLayerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();

  OverlayEntry? _sugestoesOverlayEntry;
  List<T> _sugestoesAtuais = const [];
  bool _deveExibirSugestoes = false;
  bool _focoParaSugestoes = false;
  Timer? _ocultarSugestoesTimer;
  double _larguraCampo = 0;
  double _alturaCampo = 0;
  bool _abrirSugestoesParaCima = false;
  double _alturaMaximaSugestoes = 220;

  @override
  void initState() {
    super.initState();
    _selecionados = List<T>.from(widget.selecionadosIniciais);
    _buscaController = TextEditingController();
    _buscaFocusNode = FocusNode();

    _buscaController.addListener(() {
      setState(() {});
      widget.onBuscaChanged?.call(_buscaController.text);
    });
    _buscaFocusNode.addListener(_aoMudarFoco);
  }

  // O tap numa sugestão pode fazer o campo perder o foco por um instante
  // antes do onTap do ListTile disparar (foco muda primeiro que o gesto
  // termina). Por isso a ocultação por perda de foco é adiada: se o foco
  // voltar (ex: seleção concluída e foco devolvido ao campo) ou o item for
  // selecionado antes do timer disparar, a sugestão nunca chega a sumir
  // no meio do toque.
  void _aoMudarFoco() {
    if (_buscaFocusNode.hasFocus) {
      _ocultarSugestoesTimer?.cancel();
      setState(() {
        _focoParaSugestoes = true;
      });
      return;
    }

    _ocultarSugestoesTimer?.cancel();
    _ocultarSugestoesTimer = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _focoParaSugestoes = false;
      });
    });
  }

  @override
  void didUpdateWidget(covariant SeletorGenerico<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final iniciaisMudaram = !_mesmaListaPorChave(
      oldWidget.selecionadosIniciais,
      widget.selecionadosIniciais,
    );

    if (iniciaisMudaram) {
      _selecionados = List<T>.from(widget.selecionadosIniciais);
    }
  }

  @override
  void dispose() {
    _ocultarSugestoesTimer?.cancel();
    _setDataSubscription?.cancel();
    _removerOverlaySugestoes();
    _buscaController.dispose();
    _buscaFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.sivColors;
    final textos = context.sivTextos;
    final emErro = widget.mensagemErro != null;

    final busca = _buscaController.text.trim();
    final sugestoes = busca.isEmpty
        ? _sugestoesPadrao(widget.itens)
        : _filtrarSugestoes(widget.itens);
    _sugestoesAtuais = sugestoes;
    _deveExibirSugestoes = _focoParaSugestoes && sugestoes.isNotEmpty;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _atualizarDimensoesCampo();
      _sincronizarOverlaySugestoes(context);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(widget.titulo, style: textos.secao),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!widget.onlyView && widget.onCadastrarPressed != null)
                  TextButton.icon(
                    onPressed: widget.onCadastrarPressed,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(widget.cadastrarLabel),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (!widget.onlyView)
                  Chip(
                    label: Text(
                      widget.modo == SeletorGenericoModo.unica
                          ? 'Seleção única'
                          : 'Seleção múltipla',
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        CompositedTransformTarget(
          link: _fieldLayerLink,
          child: AnimatedContainer(
            key: _fieldKey,
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:
                  widget.onlyView ? cores.superficieRecuada : cores.superficie,
              borderRadius: BorderRadius.circular(SivDimensoes.raio),
              border: widget.onlyView
                  ? null
                  : Border.all(
                      color: emErro
                          ? cores.vinho
                          : _buscaFocusNode.hasFocus
                              ? cores.aco
                              : cores.hairline,
                      width: _buscaFocusNode.hasFocus || emErro ? 2 : 1,
                    ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Chips crescem sem limite; limita altura e rola, ancorado no fim
                // (campo de busca é o último filho e fica sempre visível).
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 132),
                  child: SingleChildScrollView(
                    reverse: true,
                    child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ..._selecionados.map(
                      (item) => InputChip(
                        avatar: widget.chipAvatarBuilder?.call(context, item),
                        label: Text(widget.itemLabel(item)),
                        onDeleted: () => _removerItem(item),
                      ),
                    ),
                    SizedBox(
                      width: constraints.maxWidth,
                      child: Focus(
                        onKeyEvent: _onInputKeyEvent,
                        child: TextField(
                          controller: _buscaController,
                          focusNode: _buscaFocusNode,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            hintText: _hintText(),
                            hintStyle: textos.corpo.copyWith(
                              color: cores.textoApoio,
                            ),
                          ),
                          textInputAction: TextInputAction.done,
                          // iOS Safari: com autocorreção/sugestões o texto
                          // fica "em composição" e o app só recebe ao fechar
                          // o teclado; sem elas chega a cada letra.
                          autocorrect: false,
                          enableSuggestions: false,
                          onChanged: (value) {
                            final texto = value.trimRight();
                            if (texto.isEmpty) {
                              return;
                            }

                            final confirmou = widget.confirmarEmSeparadores.any(
                              (separador) =>
                                  separador.isNotEmpty &&
                                  texto.endsWith(separador),
                            );

                            if (!confirmou) {
                              return;
                            }

                            final melhor = _melhorCorrespondencia(
                              widget.itens,
                              sugestoes,
                            );
                            if (melhor != null) {
                              _selecionarItem(melhor);
                            }
                          },
                          onSubmitted: (_) {
                            final melhor = _melhorCorrespondencia(
                              widget.itens,
                              sugestoes,
                            );
                            if (melhor != null) {
                              _selecionarItem(melhor);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (emErro) ...[
          const SizedBox(height: 4),
          Text(
            widget.mensagemErro!,
            style: textos.apoio.copyWith(color: cores.vinho),
          ),
        ],
      ],
    );
  }

  KeyEventResult _onInputKeyEvent(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final isTab = event.logicalKey == LogicalKeyboardKey.tab;
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter;
    final isNumpadEnter = event.logicalKey == LogicalKeyboardKey.numpadEnter;

    if (isTab || isEnter || isNumpadEnter) {
      final melhor = _melhorCorrespondencia(widget.itens, _sugestoesAtuais);
      if (melhor != null) {
        _selecionarItem(melhor);
        return KeyEventResult.handled;
      }
    }

    final isBackspace = event.logicalKey == LogicalKeyboardKey.backspace;
    final campoVazio = _buscaController.text.isEmpty;

    if (isBackspace && campoVazio && _selecionados.isNotEmpty) {
      _removerUltimoItem();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  String _hintText() {
    if (widget.onlyView) {
      return '';
    }
    if (_selecionados.isEmpty) {
      return widget.hintText;
    }
    if (widget.modo == SeletorGenericoModo.unica) {
      return 'Substituir seleção';
    }

    return 'Adicionar item';
  }

  Object? _itemKey(T item) {
    return widget.itemKey?.call(item) ?? widget.itemLabel(item);
  }

  bool _mesmaListaPorChave(List<T> a, List<T> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }

    for (var i = 0; i < a.length; i++) {
      if (_itemKey(a[i]) != _itemKey(b[i])) {
        return false;
      }
    }

    return true;
  }

  bool _isSelecionado(T item) {
    final key = _itemKey(item);
    return _selecionados.any((selecionado) => _itemKey(selecionado) == key);
  }

  void _selecionarItem(T item) {
    final key = _itemKey(item);
    if (key == null) {
      return;
    }

    setState(() {
      if (widget.modo == SeletorGenericoModo.unica) {
        _selecionados = [item];
      } else {
        final jaSelecionado = _isSelecionado(item);
        if (jaSelecionado) {
          _selecionados = _selecionados
              .where((selecionado) => _itemKey(selecionado) != key)
              .toList();
        } else {
          _selecionados = [..._selecionados, item];
        }
      }

      _buscaController.clear();
    });

    widget.onChanged?.call(_selecionados);
    _removerOverlaySugestoes();

    if (widget.modo == SeletorGenericoModo.unica) {
      // Seleção única: já escolheu o item, não faz sentido manter o campo
      // em foco -- isso reabria as sugestões padrão automaticamente (busca
      // vazia + foco = _sugestoesPadrao), dando a impressão de que
      // selecionar não fechava/confirmava nada.
      _buscaFocusNode.unfocus();
      return;
    }

    // Seleção múltipla: mantém o foco pra continuar digitando/selecionando
    // o próximo item sem precisar tocar no campo de novo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      FocusScope.of(context).requestFocus(_buscaFocusNode);
    });
  }

  void _removerItem(T item) {
    final key = _itemKey(item);
    setState(() {
      _selecionados = _selecionados
          .where((selecionado) => _itemKey(selecionado) != key)
          .toList();
    });

    widget.onChanged?.call(_selecionados);
  }

  void _removerUltimoItem() {
    if (_selecionados.isEmpty) {
      return;
    }

    setState(() {
      var texto = widget.itemLabel(_selecionados.last);
      _buscaController.text = texto.substring(0, texto.length - 1);
      _selecionados =
          _selecionados.sublist(0, _selecionados.length - 1).toList();
    });

    widget.onChanged?.call(_selecionados);
  }

  static const int _quantidadeSugestoesAoFoco = 4;

  List<T> _sugestoesPadrao(List<T> itens) {
    final disponiveis = itens.where((item) {
      final selecionado = _isSelecionado(item);
      if (widget.modo == SeletorGenericoModo.multipla && selecionado) {
        return false;
      }
      return true;
    }).toList();

    return disponiveis.take(_quantidadeSugestoesAoFoco).toList();
  }

  List<T> _filtrarSugestoes(List<T> itens) {
    final busca = normalizarBusca(_buscaController.text.trim());
    if (busca.isEmpty) {
      return [];
    }

    // Quando o widget pai busca no servidor (onBuscaChanged), `itens` ja
    // vem filtrado por la -- e por criterios que o itemLabel (nome) nao
    // necessariamente reflete (ex: CPF, ID). Refiltrar aqui por
    // "nome contem o texto digitado" descartaria resultados corretos do
    // servidor sempre que a busca fosse por documento/ID em vez de nome.
    if (widget.onBuscaChanged != null) {
      final disponiveis = itens.where((item) {
        final selecionado = _isSelecionado(item);
        if (widget.modo == SeletorGenericoModo.multipla && selecionado) {
          return false;
        }
        return true;
      }).toList();

      return disponiveis.take(widget.maxSugestoes).toList();
    }

    final filtradas = itens.where((item) {
      final label = normalizarBusca(widget.itemLabel(item));
      final selecionado = _isSelecionado(item);

      if (widget.modo == SeletorGenericoModo.multipla && selecionado) {
        return false;
      }

      return label.contains(busca);
    }).toList();

    filtradas.sort((a, b) {
      final aLabel = normalizarBusca(widget.itemLabel(a));
      final bLabel = normalizarBusca(widget.itemLabel(b));

      final aStarts = aLabel.startsWith(busca);
      final bStarts = bLabel.startsWith(busca);
      if (aStarts != bStarts) {
        return aStarts ? -1 : 1;
      }

      final aIndex = aLabel.indexOf(busca);
      final bIndex = bLabel.indexOf(busca);
      if (aIndex != bIndex) {
        return aIndex.compareTo(bIndex);
      }

      return aLabel.length.compareTo(bLabel.length);
    });

    return filtradas.take(widget.maxSugestoes).toList();
  }

  T? _melhorCorrespondencia(List<T> itens, List<T> sugestoes) {
    if (sugestoes.isNotEmpty) {
      return sugestoes.first;
    }

    final busca = normalizarBusca(_buscaController.text.trim());
    if (busca.isEmpty) {
      return null;
    }

    final exata = itens.where((item) {
      final label = normalizarBusca(widget.itemLabel(item));
      final selecionado = _isSelecionado(item);

      if (widget.modo == SeletorGenericoModo.multipla && selecionado) {
        return false;
      }

      return label == busca;
    });

    return exata.isNotEmpty ? exata.first : null;
  }

  void _atualizarDimensoesCampo() {
    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    // O campo pode estar na árvore sem ter passado por layout (aba/dialog fora
    // de tela, lista preguiçosa): ler `size` assim lança "RenderBox was not
    // laid out". O próximo build agenda a medição de novo.
    if (renderBox == null || !renderBox.attached || !renderBox.hasSize) {
      return;
    }

    final largura = renderBox.size.width;
    final altura = renderBox.size.height;
    var precisaReconstruir = false;

    if (largura != _larguraCampo || altura != _alturaCampo) {
      _larguraCampo = largura;
      _alturaCampo = altura;
      precisaReconstruir = true;
    }

    // Sem isso, a sugestão sempre abria pra baixo com altura fixa (220) --
    // em telas pequenas ou quando o campo está perto do fim da tela (ex:
    // um seletor dentro de um dialog longo), o dropdown renderizava parte
    // ou tudo fora da área visível. Como ele é um Overlay de root (não um
    // widget dentro do scroll do dialog), não tinha como rolar até lá:
    // algumas opções ficavam simplesmente inalcançáveis. Mede o espaço
    // disponível acima/abaixo do campo e decide o lado + altura máxima.
    final overlayBox = Overlay.of(context, rootOverlay: true)
        .context
        .findRenderObject() as RenderBox?;
    if (overlayBox != null && overlayBox.hasSize) {
      final posicaoCampo = renderBox.localToGlobal(
        Offset.zero,
        ancestor: overlayBox,
      );
      final alturaDisponivelTela =
          overlayBox.size.height - MediaQuery.of(context).viewInsets.bottom;

      const margem = 8.0;
      const alturaIdeal = 220.0;
      const alturaMinima = 120.0;

      final espacoAbaixo =
          alturaDisponivelTela - (posicaoCampo.dy + altura) - margem;
      final espacoAcima = posicaoCampo.dy - margem;

      final abrirParaCima =
          espacoAbaixo < alturaMinima && espacoAcima > espacoAbaixo;
      final espacoEscolhido = abrirParaCima ? espacoAcima : espacoAbaixo;
      final alturaMaxima = espacoEscolhido.clamp(alturaMinima, alturaIdeal);

      if (abrirParaCima != _abrirSugestoesParaCima ||
          alturaMaxima != _alturaMaximaSugestoes) {
        _abrirSugestoesParaCima = abrirParaCima;
        _alturaMaximaSugestoes = alturaMaxima;
        precisaReconstruir = true;
      }
    }

    if (precisaReconstruir) {
      _sugestoesOverlayEntry?.markNeedsBuild();
    }
  }

  void _sincronizarOverlaySugestoes(BuildContext context) {
    if (!_deveExibirSugestoes) {
      _removerOverlaySugestoes();
      return;
    }

    if (_sugestoesOverlayEntry == null) {
      _sugestoesOverlayEntry = OverlayEntry(
        builder: (_) => _buildSugestoesOverlay(context),
      );
      Overlay.of(context, rootOverlay: true).insert(_sugestoesOverlayEntry!);
      return;
    }

    _sugestoesOverlayEntry?.markNeedsBuild();
  }

  Widget _buildSugestoesOverlay(BuildContext context) {
    final cores = context.sivColors;
    final textos = context.sivTextos;
    final busca = _buscaController.text.trim();
    final exibirCadastrar = !widget.onlyView &&
        widget.onCadastrarPressed != null &&
        busca.isNotEmpty;

    return Positioned.fill(
      child: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              _buscaFocusNode.unfocus();
              _buscaController.clear();
            },
            child: const SizedBox.expand(),
          ),
          CompositedTransformFollower(
            link: _fieldLayerLink,
            showWhenUnlinked: false,
            // Abre pra baixo por padrão (ancora canto inferior do campo no
            // canto superior do dropdown); quando não cabe, inverte
            // (ancora canto superior do campo no canto inferior do
            // dropdown, abrindo pra cima) -- ver _atualizarDimensoesCampo.
            targetAnchor: _abrirSugestoesParaCima
                ? Alignment.topLeft
                : Alignment.bottomLeft,
            followerAnchor: _abrirSugestoesParaCima
                ? Alignment.bottomLeft
                : Alignment.topLeft,
            offset: Offset(0, _abrirSugestoesParaCima ? -6 : 6),
            child: Material(
              elevation: 4,
              color: cores.superficie,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SivDimensoes.raio),
                side: BorderSide(color: cores.hairline),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: _alturaMaximaSugestoes,
                  minWidth: _larguraCampo,
                  maxWidth: _larguraCampo,
                ),
                child: _sugestoesAtuais.isEmpty && !exibirCadastrar
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Nenhum item encontrado.',
                          style: textos.apoio,
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount:
                            _sugestoesAtuais.length + (exibirCadastrar ? 1 : 0),
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: cores.hairline),
                        itemBuilder: (context, index) {
                          if (index >= _sugestoesAtuais.length) {
                            return ExcludeFocus(
                              child: ListTile(
                                dense: true,
                                leading: const Icon(Icons.add, size: 18),
                                title: Text(
                                  'Cadastrar "$busca" como novo',
                                  style: textos.corpo.copyWith(
                                    color: cores.acoProfundo,
                                  ),
                                ),
                                onTap: widget.onCadastrarPressed,
                              ),
                            );
                          }

                          final item = _sugestoesAtuais[index];
                          return ExcludeFocus(
                            child: ListTile(
                              dense: true,
                              leading: widget.sugestaoLeadingBuilder?.call(
                                context,
                                item,
                              ),
                              trailing: widget.sugestaoTrailingBuilder?.call(
                                context,
                                item,
                              ),
                              title: Text(
                                widget.itemLabel(item),
                                style: textos.corpo,
                              ),
                              onTap: () => _selecionarItem(item),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removerOverlaySugestoes() {
    _sugestoesOverlayEntry?.remove();
    _sugestoesOverlayEntry = null;
  }
}

// Acentos não deveriam importar na busca ("cartao" == "cartão"). Troca
// caracteres acentuados comuns do pt-BR pelo equivalente sem acento antes
// de comparar -- evitando trazer uma dependência só pra isso.
const _comAcento =
    'àáâãäåèéêëìíîïòóôõöùúûüçñÀÁÂÃÄÅÈÉÊËÌÍÎÏÒÓÔÕÖÙÚÛÜÇÑ';
const _semAcento =
    'aaaaaaeeeeiiiiooooouuuucnAAAAAAEEEEIIIIOOOOOUUUUCN';

String normalizarBusca(String texto) {
  final buffer = StringBuffer();
  for (final codeUnit in texto.toLowerCase().runes) {
    final char = String.fromCharCode(codeUnit);
    final indice = _comAcento.indexOf(char);
    buffer.write(indice >= 0 ? _semAcento[indice] : char);
  }
  return buffer.toString();
}
