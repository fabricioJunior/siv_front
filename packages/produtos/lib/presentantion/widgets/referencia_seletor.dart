import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:core/presentation/debouncer.dart';
import 'package:core/seletores.dart';
import 'package:flutter/material.dart';
import 'package:produtos/models.dart';
import 'package:produtos/presentation.dart';

enum ReferenciaSeletorModo { unica, multipla }

// ignore: must_be_immutable
class ReferenciaSeletor extends StatefulWidget implements ISeletor {
  final ReferenciaSeletorModo modo;
  final List<Referencia> referenciasSelecionadasIniciais;
  final List<int> idReferenciasSelecionadasIniciais;
  final ValueChanged<List<Referencia>>? onReferenciaChanged;

  @override
  final Function(List<SelectData>)? onChanged;
  final String titulo;

  /// Campo fechado que abre a busca (tela cheia no celular).
  final bool compacto;
  // Controla se a opcao "Cadastrar referencia" aparece no seletor. So faz sentido em telas onde
  // criar uma referencia nova no meio do fluxo e util (ex: cadastro de produto); em telas de
  // FILTRO (historico de estoque, filtrar produtos por referencia) ou selecao pontual pra imprimir
  // etiqueta de algo que ja existe, nao faz sentido oferecer criar uma referencia vazia ali.
  final bool permitirCadastro;

  const ReferenciaSeletor({
    super.key,
    this.compacto = false,
    this.modo = ReferenciaSeletorModo.unica,
    this.referenciasSelecionadasIniciais = const [],
    this.idReferenciasSelecionadasIniciais = const [],
    this.onReferenciaChanged,
    this.onChanged,
    this.titulo = 'Referências',
    this.permitirCadastro = true,
  });

  @override
  State<ReferenciaSeletor> createState() => _ReferenciaSeletorState();

  @override
  List<SelectData> get itemsSelecionadosInicial =>
      referenciasSelecionadasIniciais
          .map(
            (referencia) => DadoInicial(
              id: referencia.id ?? 0,
              nome: referencia.nome,
              data: {'referencia': referencia.toString()},
            ),
          )
          .toList();
}

class _ReferenciaSeletorState extends State<ReferenciaSeletor> {
  final _debouncer = Debouncer(milliseconds: 300);
  ReferenciasState? _ultimo;
  List<Referencia>? _atuais;
  String _busca = '';
  late final ReferenciasBloc _referenciasBloc;
  Set<int>? _idsExternosSelecionados;

  @override
  void initState() {
    super.initState();
    _referenciasBloc = sl<ReferenciasBloc>()
      ..add(
        ReferenciasIniciou(
          inativo: false,
          idsReferenciasSelecionadasIniciais:
              widget.idReferenciasSelecionadasIniciais,
        ),
      );
  }

  @override
  void dispose() {
    _debouncer.cancel();
    _referenciasBloc.close();
    super.dispose();
  }

  // A cada letra (parado por 300 ms) busca no servidor. Mantém a última lista
  // visível enquanto a busca roda; senão o campo some e perde o foco.
  void _onBuscaChanged(String texto) {
    _busca = texto.trim();
    _debouncer.run(() {
      if (!mounted) return;
      final b = _busca.isEmpty ? null : _busca;
      _referenciasBloc.add(ReferenciasIniciou(busca: b, inativo: false, idsReferenciasSelecionadasIniciais: widget.idReferenciasSelecionadasIniciais));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<ReferenciasBloc>.value(
      value: _referenciasBloc,
      child: BlocBuilder<ReferenciasBloc, ReferenciasState>(
        builder: (context, state) {
          if (state is ReferenciasCarregarSucesso) _ultimo = state;
          final carregando = state is ReferenciasCarregarEmProgresso;
          if (carregando && _ultimo == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final estado = carregando ? _ultimo! : state;

          if (state is ReferenciasCarregarFalha) {
            return _mensagem(
              context,
              'Não foi possível carregar as referências.',
              theme.colorScheme.error,
            );
          }

          if (estado.referencias.isEmpty && _busca.isEmpty) {
            return _mensagem(
              context,
              'Nenhuma referência disponível para seleção.',
              theme.colorScheme.onSurfaceVariant,
            );
          }

          final seletor = SeletorGenerico<Referencia>(
            onBuscaChanged: _onBuscaChanged,
            itens: estado.referencias,
            itemLabel: (referencia) =>
                '(${referencia.id ?? 'sem ID'}) ${referencia.nome} ',
            itemKey: (referencia) => referencia.id ?? referencia.nome,
            modo: widget.modo == ReferenciaSeletorModo.unica
                ? SeletorGenericoModo.unica
                : SeletorGenericoModo.multipla,
            selecionadosIniciais: _atuais ?? ( _idsExternosSelecionados != null
                ? estado.referencias
                      .where((r) => _idsExternosSelecionados!.contains(r.id))
                      .toList()
                : estado.referenciasSelecionadas
                      .where(
                        (referenciaInicial) => estado.referencias.any(
                          (referencia) =>
                              _mesmaReferencia(referencia, referenciaInicial),
                        ),
                      )
                      .toList()),
            onChanged: (selecionadas) {
              _atuais = selecionadas;
              final dados = selecionadas
                  .where((item) => item.id != null)
                  .map(
                    (item) => SelectData(
                      id: item.id!,
                      nome: item.nome,
                      data: {'referencia': item.toString()},
                    ),
                  )
                  .toList();
              widget.onReferenciaChanged?.call(selecionadas);
              widget.onChanged?.call(dados);
            },
            titulo: widget.titulo,
            hintText: 'Digite para buscar uma referência',
            maxSugestoes: 5,
            chipAvatarBuilder: (_, __) =>
                const Icon(Icons.tag_outlined, size: 16),

            sugestaoLeadingBuilder: (context, __) {
              final colorScheme = Theme.of(context).colorScheme;
              return CircleAvatar(
                radius: 14,
                backgroundColor: colorScheme.tertiaryContainer,
                child: Icon(
                  Icons.sell_outlined,
                  size: 14,
                  color: colorScheme.onTertiaryContainer,
                ),
              );
            },
            confirmarEmSeparadores: const [',', ';'],
            toSelectData: (Referencia item) {
              return SelectData(
                id: item.id!,
                nome: item.nome,
                data: {'referencia': item.toString()},
              );
            },
            cadastrarLabel: 'Cadastrar referência',
            onCadastrarPressed: widget.permitirCadastro
                ? () async {
                    final criadaId = await ReferenciaCadastroPage.show(
                      context: context,
                    );
                    if (criadaId != null) {
                      _referenciasBloc.add(
                        ReferenciasIniciou(
                          inativo: false,
                          idsReferenciasSelecionadasIniciais:
                              widget.idReferenciasSelecionadasIniciais,
                        ),
                      );
                    }
                  }
                : null,
          );
          return widget.compacto
              ? SeletorGenericoCompacto<Referencia>(seletor: seletor)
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

  bool _mesmaReferencia(Referencia a, Referencia b) {
    if (a.id != null && b.id != null) {
      return a.id == b.id;
    }
    return a.nome == b.nome;
  }
}
