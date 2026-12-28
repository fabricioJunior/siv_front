part of 'ecommerce_configuracao_bloc.dart';

class EcommerceConfiguracaoState extends Equatable {
  final int? id;
  final int? empresaId;
  final String? titulo;
  final String? subtitulo;
  final String? descricao;
  final String? icone;
  final int? empresaEstoqueId;
  final int? tabelaDePrecoId;
  final int? terminalId;
  final List<int> formasDePagamentoIds;
  final bool aceitaEntregaSemFrete;
  final double toleranciaFrete;
  final String ordenacaoPadrao;
  final String? erro;
  final EcommerceConfiguracaoStep step;

  const EcommerceConfiguracaoState({
    this.id,
    this.empresaId,
    this.titulo,
    this.subtitulo,
    this.descricao,
    this.icone,
    this.empresaEstoqueId,
    this.tabelaDePrecoId,
    this.terminalId,
    this.formasDePagamentoIds = const [],
    this.aceitaEntregaSemFrete = false,
    this.toleranciaFrete = 1.0,
    this.ordenacaoPadrao = 'padrao',
    this.erro,
    required this.step,
  });

  EcommerceConfiguracaoState.fromModel(
    Ecommerce ecommerce, {
    EcommerceConfiguracaoStep? step,
  })  : id = ecommerce.id,
        empresaId = ecommerce.empresaId,
        titulo = ecommerce.titulo,
        subtitulo = ecommerce.subtitulo,
        descricao = ecommerce.descricao,
        icone = ecommerce.icone,
        empresaEstoqueId = ecommerce.empresaEstoqueId,
        tabelaDePrecoId = ecommerce.tabelaDePrecoId,
        terminalId = ecommerce.terminalId,
        formasDePagamentoIds = ecommerce.formasDePagamentoIds,
        aceitaEntregaSemFrete = ecommerce.aceitaEntregaSemFrete,
        toleranciaFrete = ecommerce.toleranciaFrete,
        ordenacaoPadrao = ecommerce.ordenacaoPadrao,
        erro = null,
        step = step ?? EcommerceConfiguracaoStep.carregado;

  EcommerceConfiguracaoState copyWith({
    int? id,
    int? empresaId,
    String? titulo,
    String? subtitulo,
    String? descricao,
    String? icone,
    int? empresaEstoqueId,
    int? tabelaDePrecoId,
    int? terminalId,
    List<int>? formasDePagamentoIds,
    bool? aceitaEntregaSemFrete,
    double? toleranciaFrete,
    String? ordenacaoPadrao,
    String? erro,
    EcommerceConfiguracaoStep? step,
  }) {
    return EcommerceConfiguracaoState(
      id: id ?? this.id,
      empresaId: empresaId ?? this.empresaId,
      titulo: titulo ?? this.titulo,
      subtitulo: subtitulo ?? this.subtitulo,
      descricao: descricao ?? this.descricao,
      icone: icone ?? this.icone,
      empresaEstoqueId: empresaEstoqueId ?? this.empresaEstoqueId,
      tabelaDePrecoId: tabelaDePrecoId ?? this.tabelaDePrecoId,
      terminalId: terminalId ?? this.terminalId,
      formasDePagamentoIds: formasDePagamentoIds ?? this.formasDePagamentoIds,
      aceitaEntregaSemFrete: aceitaEntregaSemFrete ?? this.aceitaEntregaSemFrete,
      toleranciaFrete: toleranciaFrete ?? this.toleranciaFrete,
      ordenacaoPadrao: ordenacaoPadrao ?? this.ordenacaoPadrao,
      erro: erro,
      step: step ?? this.step,
    );
  }

  @override
  List<Object?> get props => [
        id,
        empresaId,
        titulo,
        subtitulo,
        descricao,
        icone,
        empresaEstoqueId,
        tabelaDePrecoId,
        terminalId,
        formasDePagamentoIds,
        aceitaEntregaSemFrete,
        toleranciaFrete,
        ordenacaoPadrao,
        erro,
        step,
      ];
}

enum EcommerceConfiguracaoStep {
  inicial,
  carregando,
  carregado,
  editando,
  salvo,
  criado,
  falha,
}
