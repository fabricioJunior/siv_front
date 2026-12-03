import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:core/presentation/debouncer.dart';
import 'package:flutter/material.dart';
import 'package:produtos/models.dart';
import 'package:produtos/presentation.dart';
import 'package:core/seletores.dart';

enum TamanhoSeletorModo { unica, multipla }

// ignore: must_be_immutable
class TamanhoSeletor extends StatefulWidget implements ISeletor {
  final TamanhoSeletorModo modo;
  final List<Tamanho> tamanhosSelecionadosIniciais;
  final ValueChanged<List<Tamanho>>? onTamanhosChanged;

  @override
  final Function(List<SelectData>)? onChanged;
  final String titulo;

  /// Campo fechado que abre a busca (tela cheia no celular).
  final bool compacto;

  const TamanhoSeletor({
    super.key,
    this.compacto = false,
    this.modo = TamanhoSeletorModo.unica,
    this.tamanhosSelecionadosIniciais = const [],
    this.onTamanhosChanged,
    this.onChanged,
    this.titulo = 'Tamanhos',
  });

  @override
  State<TamanhoSeletor> createState() => _TamanhoSeletorState();

  @override
  List<SelectData> get itemsSelecionadosInicial => tamanhosSelecionadosIniciais
      .map(
        (tamanho) => SelectData(
          id: tamanho.id ?? 0,
          nome: tamanho.nome,
          data: {'tamanho': tamanho.toString()},
        ),
      )
      .toList();
}

class _TamanhoSeletorState extends State<TamanhoSeletor> {
  final _debouncer = Debouncer(milliseconds: 300);
  TamanhosState? _ultimo;
  List<Tamanho>? _atuais;
  String _busca = '';
  late final TamanhosBloc _tamanhosBloc;
  Set<int>? _idsExternosSelecionados;

  @override
  void initState() {
    super.initState();
    _tamanhosBloc = sl<TamanhosBloc>()..add(TamanhosIniciou(inativo: false));
  }

  @override
  void dispose() {
    _debouncer.cancel();
    _tamanhosBloc.close();
    super.dispose();
  }

  // A cada letra (parado por 300 ms) busca no servidor. Mantém a última lista
  // visível enquanto a busca roda; senão o campo some e perde o foco.
  void _onBuscaChanged(String texto) {
    _busca = texto.trim();
    _debouncer.run(() {
      if (!mounted) return;
      final b = _busca.isEmpty ? null : _busca;
      _tamanhosBloc.add(TamanhosIniciou(busca: b, inativo: false));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<TamanhosBloc>.value(
      value: _tamanhosBloc,
      child: BlocBuilder<TamanhosBloc, TamanhosState>(
        builder: (context, state) {
          if (state is TamanhosCarregarSucesso) _ultimo = state;
          final carregando = state is TamanhosCarregarEmProgresso ||
              state is TamanhosDesativarEmProgresso;
          if (carregando && _ultimo == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final estado = carregando ? _ultimo! : state;

          if (state is TamanhosCarregarFalha ||
              state is TamanhosDesativarFalha) {
            return _mensagem(
              context,
              'Não foi possível carregar os tamanhos.',
              theme.colorScheme.error,
            );
          }

          if (estado.tamanhos.isEmpty && _busca.isEmpty) {
            return _mensagem(
              context,
              'Nenhum tamanho disponível para seleção.',
              theme.colorScheme.onSurfaceVariant,
            );
          }

          final tamanhosAtivos = estado.tamanhos
              .where((tamanho) => !tamanho.inativo)
              .toList();

          final seletor = SeletorGenerico<Tamanho>(
            onBuscaChanged: _onBuscaChanged,
            itens: tamanhosAtivos,
            itemLabel: (tamanho) => tamanho.nome,
            itemKey: (tamanho) => tamanho.id ?? tamanho.nome,
            modo: widget.modo == TamanhoSeletorModo.unica
                ? SeletorGenericoModo.unica
                : SeletorGenericoModo.multipla,
            selecionadosIniciais: _atuais ?? ( _idsExternosSelecionados != null
                ? tamanhosAtivos
                      .where((t) => _idsExternosSelecionados!.contains(t.id))
                      .toList()
                : widget.tamanhosSelecionadosIniciais
                      .where(
                        (tamanhoInicial) => tamanhosAtivos.any(
                          (tamanhoAtivo) =>
                              _mesmoTamanho(tamanhoAtivo, tamanhoInicial),
                        ),
                      )
                      .toList()),
            onChanged: (dados) {
              _atuais = dados;
              widget.onTamanhosChanged?.call(dados);
              widget.onChanged?.call(
                dados.map((t) {
                  return SelectData(
                    id: t.id ?? 0,
                    nome: t.nome,
                    data: {'tamanho': t.toString()},
                  );
                }).toList(),
              );
            },
            titulo: widget.titulo,
            hintText: 'Digite para buscar um tamanho',
            maxSugestoes: 3,
            chipAvatarBuilder: (_, __) =>
                const Icon(Icons.straighten_outlined, size: 16),
            sugestaoLeadingBuilder: (context, __) {
              final colorScheme = Theme.of(context).colorScheme;
              return CircleAvatar(
                radius: 14,
                backgroundColor: colorScheme.secondaryContainer,
                child: Icon(
                  Icons.straighten,
                  size: 14,
                  color: colorScheme.onSecondaryContainer,
                ),
              );
            },
            confirmarEmSeparadores: const [',', ';'],
            toSelectData: (Tamanho item) {
              return SelectData(
                id: item.id!,
                nome: item.nome,
                data: {'tamanho': item.toString()},
              );
            },
            cadastrarLabel: 'Cadastrar tamanho',
            onCadastrarPressed: () async {
              final salvou = await TamanhoModal.show(context: context);
              if (salvou == true) {
                _tamanhosBloc.add(TamanhosIniciou(inativo: false));
              }
            },
          );
          return widget.compacto
              ? SeletorGenericoCompacto<Tamanho>(seletor: seletor)
              : seletor;
        },
      ),
    );
  }

  Widget _mensagem(BuildContext context, String texto, Color cor) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        texto,
        style: theme.textTheme.bodyMedium?.copyWith(color: cor),
      ),
    );
  }

  bool _mesmoTamanho(Tamanho a, Tamanho b) {
    if (a.id != null && b.id != null) {
      return a.id == b.id;
    }
    return a.nome == b.nome;
  }
}
