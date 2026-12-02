import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:core/presentation/debouncer.dart';
import 'package:core/seletores.dart';
import 'package:flutter/material.dart';
import 'package:produtos/models.dart';
import 'package:produtos/presentation.dart';

enum CorSeletorModo { unica, multipla }

// ignore: must_be_immutable
class CorSeletor extends StatefulWidget implements ISeletor {
  final CorSeletorModo modo;
  final List<Cor> coresSelecionadasIniciais;
  final ValueChanged<List<Cor>>? onCorChanged;
  @override
  final Function(List<SelectData>)? onChanged;
  final String titulo;

  /// Campo fechado que abre a busca (tela cheia no celular).
  final bool compacto;

  const CorSeletor({
    super.key,
    this.compacto = false,
    this.modo = CorSeletorModo.unica,
    this.coresSelecionadasIniciais = const [],
    this.onCorChanged,
    this.titulo = 'Cores',
    this.onChanged,
  });

  @override
  State<CorSeletor> createState() => _CorSeletorState();

  @override
  List<SelectData> get itemsSelecionadosInicial => coresSelecionadasIniciais
      .map(
        (cor) => SelectData(
          id: cor.id ?? 0,
          nome: cor.nome,
          data: {'cor': cor.toString()},
        ),
      )
      .toList();
}

class _CorSeletorState extends State<CorSeletor> {
  final _debouncer = Debouncer(milliseconds: 300);
  CoresState? _ultimo;
  List<Cor>? _atuais;
  String _busca = '';
  late final CoresBloc _coresBloc;
  Set<int>? _idsExternosSelecionados;

  @override
  void initState() {
    super.initState();
    _coresBloc = sl<CoresBloc>()..add(CoresIniciou());
  }

  @override
  void dispose() {
    _debouncer.cancel();
    _coresBloc.close();
    super.dispose();
  }

  // A cada letra (parado por 300 ms) busca no servidor. Mantém a última lista
  // visível enquanto a busca roda; senão o campo some e perde o foco.
  void _onBuscaChanged(String texto) {
    _busca = texto.trim();
    _debouncer.run(() {
      if (!mounted) return;
      final b = _busca.isEmpty ? null : _busca;
      _coresBloc.add(CoresIniciou(busca: b));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<CoresBloc>.value(
      value: _coresBloc,
      child: BlocBuilder<CoresBloc, CoresState>(
        builder: (context, state) {
          if (state is CoresCarregarSucesso) _ultimo = state;
          final carregando = state is CoresCarregarEmProgresso ||
              state is CoresDesativarEmProgresso;
          if (carregando && _ultimo == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final estado = carregando ? _ultimo! : state;

          if (state is CoresCarregarFalha || state is CoresDesativarFalha) {
            return _mensagem(
              context,
              'Não foi possível carregar as cores.',
              theme.colorScheme.error,
            );
          }

          if (estado.cores.isEmpty && _busca.isEmpty) {
            return _mensagem(
              context,
              'Nenhuma cor disponível para seleção.',
              theme.colorScheme.onSurfaceVariant,
            );
          }

          final coresAtivas = estado.cores
              .where((cor) => !(cor.inativo ?? false))
              .toList();

          final seletor = SeletorGenerico<Cor>(
            onBuscaChanged: _onBuscaChanged,
            toSelectData: (item) {
              return SelectData(
                id: item.id!,
                nome: item.nome,
                data: {'cor': item.toString()},
              );
            },
            itens: coresAtivas,
            itemLabel: (cor) => cor.nome,
            itemKey: (cor) => cor.id ?? cor.nome,
            modo: widget.modo == CorSeletorModo.unica
                ? SeletorGenericoModo.unica
                : SeletorGenericoModo.multipla,
            selecionadosIniciais: _atuais ?? ( _idsExternosSelecionados != null
                ? coresAtivas
                      .where((c) => _idsExternosSelecionados!.contains(c.id))
                      .toList()
                : widget.coresSelecionadasIniciais
                      .where(
                        (corInicial) => coresAtivas.any(
                          (corAtiva) => _mesmaCor(corAtiva, corInicial),
                        ),
                      )
                      .toList()),
            onChanged: (List<Cor> selecionados) {
              _atuais = selecionados;
              widget.onCorChanged?.call(selecionados);
              widget.onChanged?.call(
                selecionados
                    .map(
                      (cor) => SelectData(
                        id: cor.id ?? 0,
                        nome: cor.nome,
                        data: {'cor': cor.toString()},
                      ),
                    )
                    .toList(),
              );
            },
            titulo: widget.titulo,
            hintText: 'Digite para buscar uma cor',
            maxSugestoes: 3,
            chipAvatarBuilder: (_, __) =>
                const Icon(Icons.palette_outlined, size: 16),
            sugestaoLeadingBuilder: (context, __) {
              final colorScheme = Theme.of(context).colorScheme;
              return CircleAvatar(
                radius: 14,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.palette,
                  size: 14,
                  color: colorScheme.onPrimaryContainer,
                ),
              );
            },
            confirmarEmSeparadores: const [',', ';'],
            cadastrarLabel: 'Cadastrar cor',
            onCadastrarPressed: () async {
              final salvou = await CorModal.show(context: context);
              if (salvou == true) {
                _coresBloc.add(CoresIniciou());
              }
            },
          );
          return widget.compacto
              ? SeletorGenericoCompacto<Cor>(seletor: seletor)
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

  bool _mesmaCor(Cor a, Cor b) {
    if (a.id != null && b.id != null) {
      return a.id == b.id;
    }
    return a.nome == b.nome;
  }
}
