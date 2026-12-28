import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/presentation/widgets/banner_link_editor.dart';
import 'package:core/arquivos.dart';
import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:core/presentation.dart';
import 'package:core/seletores.dart';
import 'package:core/sessao.dart';
import 'package:core/tema.dart';
import 'package:financeiro/domain/models/forma_de_pagamento.dart';
import 'package:financeiro/presentation/widgets/formas_de_pagamento_seletor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const toleranciaFretePadrao = 1.0;
const toleranciaFreteMaxima = 100.0;

/// Vazio = padrão; texto inválido = null.
double? interpretarToleranciaFrete(String? texto) {
  final t = (texto ?? '').trim().replaceAll(',', '.');
  if (t.isEmpty) return toleranciaFretePadrao;
  return double.tryParse(t);
}

String formatarToleranciaFrete(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

String? validarToleranciaFrete(String? texto) {
  final v = interpretarToleranciaFrete(texto);
  if (v == null) return 'Informe um valor válido';
  if (v < 0) return 'O valor não pode ser negativo';
  if (v > toleranciaFreteMaxima) return 'O valor máximo é R\$ 100,00';
  return null;
}

/// Aciona o salvar do formulário de fora dele -- o botão primário mora na
/// barra de título da página (5a), não dentro do painel.
class EcommerceConfiguracaoFormularioController {
  VoidCallback? _salvar;

  void _bind(VoidCallback? salvar) => _salvar = salvar;

  void salvar() => _salvar?.call();
}

/// Formulário de dados/identidade/integração do e-commerce, compartilhado
/// pelas rotas `/ecommerces` (mestre-detalhe) e `/configuracao_ecommerce`
/// (atalho que abre o mesmo formulário com o canal selecionado).
class EcommerceConfiguracaoFormulario extends StatefulWidget {
  final int? empresaId;
  final int? ecommerceId;
  final int? referenciasPublicadas;
  final VoidCallback? onSalvou;
  final VoidCallback? onExcluido;
  final EcommerceConfiguracaoFormularioController? controller;
  final SeletorWidget tabelaDePrecoSeletor;
  final SeletorWidget empresaSeletor;
  final SeletorPorEmpresaWidget terminalSeletor;

  const EcommerceConfiguracaoFormulario({
    super.key,
    this.empresaId,
    this.ecommerceId,
    this.referenciasPublicadas,
    this.onSalvou,
    this.onExcluido,
    this.controller,
    required this.tabelaDePrecoSeletor,
    required this.empresaSeletor,
    required this.terminalSeletor,
  });

  @override
  State<EcommerceConfiguracaoFormulario> createState() =>
      _EcommerceConfiguracaoFormularioState();
}

class _EcommerceConfiguracaoFormularioState
    extends State<EcommerceConfiguracaoFormulario> {
  static const _corAbaAtiva = Color(0xFF5980A6);
  static const _abas = ['Design', 'Integração', 'Configurações'];

  int _abaSelecionada = 0;

  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _subtituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _iconeController = TextEditingController();
  final _toleranciaController = TextEditingController();
  bool _toleranciaPreenchida = false;

  late final int _empresaId;
  late final EcommerceConfiguracaoBloc _bloc;

  @override
  void initState() {
    super.initState();
    _empresaId =
        widget.empresaId ?? sl<IAcessoGlobalSessao>().empresaIdDaSessao ?? 0;
    _bloc = sl<EcommerceConfiguracaoBloc>()
      ..add(
        EcommerceConfiguracaoIniciou(
          empresaId: _empresaId,
          ecommerceId: widget.ecommerceId,
        ),
      );
    widget.controller?._bind(_salvar);
  }

  @override
  void didUpdateWidget(covariant EcommerceConfiguracaoFormulario oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._bind(null);
      widget.controller?._bind(_salvar);
    }
  }

  void _salvar() {
    if (_formKey.currentState?.validate() ?? false) {
      _bloc.add(const EcommerceConfiguracaoSalvou());
    }
  }

  @override
  void dispose() {
    widget.controller?._bind(null);
    _tituloController.dispose();
    _subtituloController.dispose();
    _descricaoController.dispose();
    _iconeController.dispose();
    _toleranciaController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EcommerceConfiguracaoBloc>.value(
      value: _bloc,
      child: BlocListener<EcommerceConfiguracaoBloc, EcommerceConfiguracaoState>(
        listener: (context, state) {
          if (state.step == EcommerceConfiguracaoStep.criado ||
              state.step == EcommerceConfiguracaoStep.salvo) {
            SivAviso.mostrar(context, mensagem: 'Configuração salva.');
            widget.onSalvou?.call();
          }
          if (state.step == EcommerceConfiguracaoStep.falha && state.erro != null) {
            SivAviso.mostrar(context, mensagem: state.erro!, tipo: SivAvisoTipo.falha);
          }
        },
        child: BlocBuilder<EcommerceConfiguracaoBloc, EcommerceConfiguracaoState>(
          builder: (context, state) {
            if (state.step == EcommerceConfiguracaoStep.carregando ||
                state.step == EcommerceConfiguracaoStep.inicial) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (state.titulo != null && _tituloController.text.isEmpty) {
              _tituloController.text = state.titulo!;
            }
            if (state.subtitulo != null && _subtituloController.text.isEmpty) {
              _subtituloController.text = state.subtitulo!;
            }
            if (state.descricao != null && _descricaoController.text.isEmpty) {
              _descricaoController.text = state.descricao!;
            }
            if (state.icone != null && _iconeController.text.isEmpty) {
              _iconeController.text = state.icone!;
            }

            if (!_toleranciaPreenchida && state.step == EcommerceConfiguracaoStep.carregado) {
              _toleranciaPreenchida = true;
              _toleranciaController.text = formatarToleranciaFrete(state.toleranciaFrete);
            }

            final abaDesign = _BlueprintBox(
              titulo: 'Identidade do canal',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _tituloController,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Informe o título'
                        : null,
                    onChanged: (value) => _emitirEdicao(context, state),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _subtituloController,
                    decoration: const InputDecoration(labelText: 'Subtítulo'),
                    onChanged: (value) => _emitirEdicao(context, state),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descricaoController,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                    maxLines: 3,
                    onChanged: (value) => _emitirEdicao(context, state),
                  ),
                  const SizedBox(height: 12),
                  // Não há uploader de imagem reutilizável no projeto -- fallback simples
                  // de URL até existir uma tela/serviço de upload dedicado.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _iconePreview(context),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _iconeController,
                          decoration: const InputDecoration(
                            labelText: 'Ícone (URL)',
                            hintText: 'https://...',
                          ),
                          onChanged: (value) {
                            setState(() {});
                            _emitirEdicao(context, state);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final abaConfiguracoes = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BlueprintBox(
                  titulo: 'De onde o site puxa',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      widget.empresaSeletor(
                        SeletorData(
                          itemsSelecionadosInicial:
                              _idInicial(state.empresaEstoqueId),
                          onChanged: (selecionadas) => _emitirEdicao(
                            context,
                            state,
                            empresaEstoqueId: selecionadas.isEmpty
                                ? null
                                : selecionadas.first.id,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      widget.tabelaDePrecoSeletor(
                        SeletorData(
                          itemsSelecionadosInicial:
                              _idInicial(state.tabelaDePrecoId),
                          onChanged: (selecionadas) => _emitirEdicao(
                            context,
                            state,
                            tabelaDePrecoId: selecionadas.isEmpty
                                ? null
                                : selecionadas.first.id,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      widget.terminalSeletor(
                        empresaId: _empresaId,
                        tipoFiltro: 'ecommerce',
                        data: SeletorData(
                          itemsSelecionadosInicial: _idInicial(state.terminalId),
                          onChanged: (selecionadas) => _emitirEdicao(
                            context,
                            state,
                            terminalId:
                                selecionadas.isEmpty ? null : selecionadas.first.id,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Só terminais do tipo e-commerce',
                          style: context.sivTextos.apoio,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FormasDePagamentoSeletor(
                        modo: FormasDePagamentoSeletorModo.multipla,
                        tipoOperacaoFiltro: TipoOperacaoFormaPagamento.online,
                        itemsSelecionadosInicial: state.formasDePagamentoIds
                            .map((id) => SelectData(id: id, nome: '', data: const {}))
                            .toList(),
                        onFormaDePagamentoChanged: (selecionadas) => _emitirEdicao(
                          context,
                          state,
                          formasDePagamentoIds: selecionadas
                              .map((forma) => forma.id)
                              .whereType<int>()
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Material próprio: o fundo do cartão esconderia o efeito de toque.
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Aceitar entrega sem frete'),
                          subtitle: const Text(
                            'Quando ligado, o cliente pode finalizar uma compra com entrega '
                            'mesmo sem opção de frete; o valor da entrega fica a combinar '
                            'com a loja (taxa R\$ 0). Deixe desligado se a loja usa '
                            'Melhor Envio ou motoboy.',
                          ),
                          value: state.aceitaEntregaSemFrete,
                          onChanged: (v) =>
                              _emitirEdicao(context, state, aceitaEntregaSemFrete: v),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: state.ordenacaoPadrao,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Ordenação padrão dos produtos',
                          helperText: 'O visitante do site pode trocar.',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'padrao', child: Text('Ordem da lista')),
                          DropdownMenuItem(value: 'nome', child: Text('Nome (A–Z)')),
                          DropdownMenuItem(value: 'menor_preco', child: Text('Menor preço')),
                          DropdownMenuItem(value: 'maior_preco', child: Text('Maior preço')),
                          DropdownMenuItem(value: 'lancamento', child: Text('Lançamentos')),
                        ],
                        onChanged: (v) =>
                            _emitirEdicao(context, state, ordenacaoPadrao: v),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _toleranciaController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Tolerância do frete (R\$)',
                          helperText:
                              'Quanto o frete pode mudar entre o carrinho e o fechamento '
                              'sem pedir confirmação ao cliente. Acima disso o cliente vê '
                              'o novo valor e confirma antes de finalizar. Use 0 para '
                              'confirmar qualquer diferença.',
                          helperMaxLines: 5,
                        ),
                        validator: validarToleranciaFrete,
                        onChanged: (v) => _emitirEdicao(
                          context,
                          state,
                          toleranciaFrete: interpretarToleranciaFrete(v),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.id != null) ...[
                  const SizedBox(height: SivDimensoes.gapCards),
                  _BlueprintBox(
                    titulo: 'Atalhos',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _linhaAtalho(
                          context,
                          label: 'Produtos no site',
                          valor: widget.referenciasPublicadas != null
                              ? '${widget.referenciasPublicadas} referências'
                              : '—',
                          onTap: () => Navigator.of(context).pushNamed(
                            '/ecommerce_referencias',
                            arguments: {'ecommerceId': state.id, 'titulo': state.titulo},
                          ),
                        ),
                        _linhaAtalho(
                          context,
                          label: 'Vitrine do site',
                          valor: 'Menu e home',
                          onTap: () => Navigator.of(context).pushNamed(
                            '/ecommerce_vitrine',
                            arguments: {'ecommerceId': state.id},
                          ),
                        ),
                        // TODO: "Promoções exclusivas do site" não tem como filtrar por
                        // canal hoje -- Promocao.canal é genérico (loja/ecommerce), sem
                        // ecommerceId específico. Omitido até existir esse dado.
                      ],
                    ),
                  ),
                ],
              ],
            );

            final abaIntegracao = state.id != null
                ? _CardIntegracao(ecommerceId: state.id!)
                : _BlueprintBox(
                    titulo: 'Dados para integração',
                    child: Text(
                      'Salve o cadastro pra ver o ID do e-commerce e o endpoint do catálogo.',
                      style: context.sivTextos.corpo,
                    ),
                  );

            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < _abas.length; i++)
                          _AbaEcommerceConfig(
                            titulo: _abas[i],
                            ativa: _abaSelecionada == i,
                            corAtiva: _corAbaAtiva,
                            onTap: () => setState(() => _abaSelecionada = i),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: SivDimensoes.gapCards),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SivDimensoes.paginaHorizontal,
                        vertical: SivDimensoes.paginaVertical,
                      ),
                      // IndexedStack (não TabBarView) -- mantém as 3 abas
                      // sempre montadas, senão o Form.validate() ignora em
                      // silêncio os campos da aba fora de tela ao salvar.
                      child: IndexedStack(
                        index: _abaSelecionada,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              abaDesign,
                              if (state.id != null) ...[
                                const SizedBox(height: SivDimensoes.gapCards),
                                PermissaoPorNome(
                                  idComponente: 'ECOFM003',
                                  child: _EcommerceBannersBloco(
                                      ecommerceId: state.id!),
                                ),
                              ],
                            ],
                          ),
                          abaIntegracao,
                          abaConfiguracoes,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<SelectData> _idInicial(int? id) =>
      id == null ? const [] : [SelectData(id: id, nome: '', data: const {})];

  Widget _iconePreview(BuildContext context) {
    final cores = context.sivColors;
    final url = _iconeController.text;
    return ClipRRect(
      borderRadius: BorderRadius.circular(SivDimensoes.raio),
      child: Container(
        width: 56,
        height: 56,
        color: cores.superficieRecuada,
        child: url.isEmpty
            ? Icon(Icons.image_outlined, color: cores.textoApoio)
            : Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: 168,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.broken_image_outlined, color: cores.textoApoio),
              ),
      ),
    );
  }

  Widget _linhaAtalho(
    BuildContext context, {
    required String label,
    required String valor,
    required VoidCallback onTap,
  }) {
    final textos = context.sivTextos;
    final cores = context.sivColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$label · ', style: textos.corpo),
                  TextSpan(
                    text: valor,
                    style: textos.corpo.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text('Abrir →', style: TextStyle(color: cores.aco)),
          ),
        ],
      ),
    );
  }

  void _emitirEdicao(
    BuildContext context,
    EcommerceConfiguracaoState state, {
    int? empresaEstoqueId,
    int? tabelaDePrecoId,
    int? terminalId,
    List<int>? formasDePagamentoIds,
    bool? aceitaEntregaSemFrete,
    double? toleranciaFrete,
    String? ordenacaoPadrao,
  }) {
    context.read<EcommerceConfiguracaoBloc>().add(
          EcommerceConfiguracaoEditou(
            titulo: _tituloController.text,
            subtitulo: _subtituloController.text,
            descricao: _descricaoController.text,
            icone: _iconeController.text,
            empresaEstoqueId: empresaEstoqueId ?? state.empresaEstoqueId,
            tabelaDePrecoId: tabelaDePrecoId ?? state.tabelaDePrecoId,
            terminalId: terminalId ?? state.terminalId,
            formasDePagamentoIds: formasDePagamentoIds ?? state.formasDePagamentoIds,
            aceitaEntregaSemFrete:
                aceitaEntregaSemFrete ?? state.aceitaEntregaSemFrete,
            toleranciaFrete: toleranciaFrete,
            ordenacaoPadrao: ordenacaoPadrao ?? state.ordenacaoPadrao,
          ),
        );
  }
}

// Aba simples (não usa TabBar/TabController -- conteúdo fica em IndexedStack,
// ver comentário no build acima) com o mesmo tratamento visual do resto do
// app: borda inferior de 2px na cor ativa, texto a 45% de opacidade inativo.
class _AbaEcommerceConfig extends StatelessWidget {
  final String titulo;
  final bool ativa;
  final Color corAtiva;
  final VoidCallback onTap;

  const _AbaEcommerceConfig({
    required this.titulo,
    required this.ativa,
    required this.corAtiva,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textos = context.sivTextos;
    final cores = context.sivColors;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ativa ? corAtiva : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          titulo,
          style: textos.corpo.copyWith(
            fontWeight: ativa ? FontWeight.w600 : FontWeight.w400,
            color: ativa
                ? cores.textoPrincipal
                : cores.textoPrincipal.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

// Card com os dados que quem integra o site externo precisa: o id real do e-commerce (não
// confundir com empresaId) e o endpoint público do catálogo já montado com esse id.
class _CardIntegracao extends StatelessWidget {
  final int ecommerceId;

  const _CardIntegracao({required this.ecommerceId});

  String get _endpoint =>
      '/v1/e-commerce/$ecommerceId/catalogos/referencias?page=1&limit=24';

  void _copiar(BuildContext context, String texto, String rotulo) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$rotulo copiado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _BlueprintBox(
      titulo: 'Dados para integração',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _linha(
            context,
            label: 'ID do e-commerce (use este, não o da empresa)',
            valor: '$ecommerceId',
          ),
          const SizedBox(height: 8),
          _linha(context, label: 'Endpoint do catálogo público', valor: _endpoint),
        ],
      ),
    );
  }

  Widget _linha(BuildContext context, {required String label, required String valor}) {
    final textos = context.sivTextos;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textos.rotulo),
              SelectableText(valor, style: textos.codigo),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 18),
          tooltip: 'Copiar',
          onPressed: () => _copiar(context, valor, label),
        ),
      ],
    );
  }
}

// Seção com moldura blueprint e rótulo no topo.
class _BlueprintBox extends StatelessWidget {
  final String titulo;
  final Widget child;

  const _BlueprintBox({required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return SivMolduraBlueprint(
      fundo: context.sivColors.superficie,
      padding: SivDimensoes.paddingCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: context.sivTextos.rotulo),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _EcommerceBannersBloco extends StatelessWidget {
  final int ecommerceId;

  const _EcommerceBannersBloco({required this.ecommerceId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EcommerceBannersBloc>(
      create: (_) => sl<EcommerceBannersBloc>()
        ..add(EcommerceBannersIniciou(ecommerceId: ecommerceId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Builder(
              builder: (context) => OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EcommerceBannerPreviewPage(
                      banners: context.read<EcommerceBannersBloc>().state.banners,
                    ),
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Visualizar no site'),
              ),
            ),
          ),
          const SizedBox(height: SivDimensoes.gapCards),
          const _EcommerceBannersCard(
            dispositivo: EcommerceBannerDispositivo.desktop,
            titulo: 'Banners do site — Desktop',
            ajudaResolucao: 'Foto deitada. Recomendado: 2400x1200px (proporção 2:1). '
                'Assunto no centro: o site preenche a tela e corta as bordas.',
          ),
          const SizedBox(height: SivDimensoes.gapCards),
          const _EcommerceBannersCard(
            dispositivo: EcommerceBannerDispositivo.mobile,
            titulo: 'Banners do site — Mobile',
            ajudaResolucao: 'Foto em pé. Recomendado: 1080x1920px (proporção 9:16). '
                'Assunto no centro, sem nada importante na parte de baixo.',
          ),
        ],
      ),
    );
  }
}

class _EcommerceBannersCard extends StatelessWidget {
  final EcommerceBannerDispositivo dispositivo;
  final String titulo;
  final String ajudaResolucao;

  const _EcommerceBannersCard({
    required this.dispositivo,
    required this.titulo,
    required this.ajudaResolucao,
  });

  Future<void> _adicionar(BuildContext context) async {
    final bloc = context.read<EcommerceBannersBloc>();
    final arquivo = await sl<ArquivoService>().selecionarArquivoComBytes(
      extensoes: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov', 'webm'],
    );
    if (arquivo == null) return;
    if (arquivo.tamanho > 20 * 1024 * 1024) {
      if (!context.mounted) return;
      SivAviso.mostrar(
        context,
        mensagem: 'Arquivo maior que 20MB — escolha um menor.',
        tipo: SivAvisoTipo.atencao,
      );
      return;
    }
    bloc.add(
      EcommerceBannerAdicionou(
        bytes: arquivo.bytes,
        nomeArquivo: arquivo.nome,
        dispositivo: dispositivo,
      ),
    );
  }

  Future<void> _excluir(BuildContext context, int id) async {
    await SivDialogo.mostrar(
      context,
      titulo: 'Remover este banner do site?',
      variante: SivDialogoVariante.destrutivo,
      corpo: const Text('O arquivo enviado será apagado. Essa ação não pode ser desfeita.'),
      textoAcao: 'Remover',
      onConfirmar: (_) =>
          context.read<EcommerceBannersBloc>().add(EcommerceBannerExcluiu(id: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = context.sivTextos;
    final cores = context.sivColors;

    return SivCard(
      // BlocBuilder sozinho nunca mostrava `state.erro` pro usuário -- falha ao
      // enviar/excluir/reordenar banner ficava muda (sem toast, sem log visível),
      // parecia "não fez nada" mesmo quando o upload realmente falhava.
      child: BlocConsumer<EcommerceBannersBloc, EcommerceBannersState>(
        listenWhen: (previous, current) =>
            current.erro != null && current.erro!.isNotEmpty && current.erro != previous.erro,
        listener: (context, state) {
          SivAviso.mostrar(context, mensagem: state.erro!, tipo: SivAvisoTipo.falha);
        },
        builder: (context, state) {
          final banners = state.banners.where((b) => b.dispositivo == dispositivo).toList()
            ..sort((a, b) => a.ordem.compareTo(b.ordem));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text(titulo, style: textos.rotulo),
                  OutlinedButton.icon(
                    onPressed: state.enviando ? null : () => _adicionar(context),
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: const Text('Adicionar banner'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(ajudaResolucao, style: textos.apoio),
              if (state.enviando) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(value: state.progressoEnvio, color: cores.aco),
              ],
              const SizedBox(height: 12),
              if (state.step == EcommerceBannersStep.carregando)
                const Center(child: CircularProgressIndicator.adaptive())
              else if (banners.isEmpty)
                Text('Nenhum banner cadastrado.', style: textos.apoio)
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < banners.length; i++)
                      _CardBanner(
                        banner: banners[i],
                        podeSubir: i > 0,
                        podeDescer: i < banners.length - 1,
                        onExcluir: () => _excluir(context, banners[i].id),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CardBanner extends StatelessWidget {
  final EcommerceBanner banner;
  final bool podeSubir;
  final bool podeDescer;
  final VoidCallback onExcluir;

  const _CardBanner({
    required this.banner,
    required this.podeSubir,
    required this.podeDescer,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final cores = context.sivColors;
    final textos = context.sivTextos;
    final bloc = context.read<EcommerceBannersBloc>();

    return Container(
      width: 200,
      decoration: BoxDecoration(
        border: Border.all(color: cores.hairline),
        borderRadius: BorderRadius.circular(SivDimensoes.raio),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: banner.type == EcommerceBannerTipo.video
                    ? Container(
                        color: cores.superficieRecuada,
                        child: Icon(Icons.videocam_outlined, color: cores.textoApoio),
                      )
                    : Image.network(
                        banner.url,
                        fit: BoxFit.cover,
                        cacheWidth: 480,
                        errorBuilder: (_, __, ___) => Container(
                          color: cores.superficieRecuada,
                          child: Icon(Icons.image_not_supported_outlined, color: cores.textoApoio),
                        ),
                      ),
              ),
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: cores.acoEscuro,
                    borderRadius: BorderRadius.circular(SivDimensoes.raio),
                  ),
                  child: Text(
                    banner.type == EcommerceBannerTipo.video ? 'VÍDEO' : 'IMAGEM',
                    style: textos.rotulo.copyWith(color: cores.textoSobreEscuroTitulo, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
          InkWell(
            key: Key('banner-link-${banner.id}'),
            onTap: () => mostrarLinkDoBanner(context, bloc: bloc, banner: banner),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cores.hairline)),
              ),
              child: Row(
                children: [
                  Icon(Icons.link, size: 16, color: cores.textoApoio),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      banner.link?.rotulo ?? 'Sem link',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: banner.link == null ? textos.apoio : textos.corpo,
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: cores.textoApoio),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Switch(
                  value: banner.ativo,
                  onChanged: (ativo) => bloc.add(
                    EcommerceBannerAtivoAlterou(id: banner.id, ativo: ativo),
                  ),
                ),
                IconButton(
                  tooltip: 'Mover para cima',
                  icon: const Icon(Icons.arrow_upward, size: 18),
                  onPressed: podeSubir
                      ? () => bloc.add(EcommerceBannerMoveu(id: banner.id, paraCima: true))
                      : null,
                ),
                IconButton(
                  tooltip: 'Mover para baixo',
                  icon: const Icon(Icons.arrow_downward, size: 18),
                  onPressed: podeDescer
                      ? () => bloc.add(EcommerceBannerMoveu(id: banner.id, paraCima: false))
                      : null,
                ),
                IconButton(
                  tooltip: 'Remover',
                  icon: Icon(Icons.delete_outline, size: 18, color: cores.vinho),
                  onPressed: onExcluir,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
