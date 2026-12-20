part of 'promocao_bloc.dart';

class PromocaoState extends Equatable {
  final int? id;
  final String? nome;
  final String? descricao;
  final String? regras;
  final DateTime? dataInicio;
  final DateTime? dataFim;
  final String? horaInicio;
  final String? horaFim;
  final TipoDesconto tipoDesconto;
  final double? valorPercentual;
  final double? valorDescontoMaximo;
  final double? valorFixo;
  final double? valorMinimoCompra;
  final int? quantidadeMinima;
  final double? precoFixo;
  final TipoEscopo tipoEscopo;
  final List<int>? referenciaIds;
  final List<PromocaoCategoria>? categorias;
  final List<int>? excecaoReferenciaIds;
  final List<ItemComboKit>? comboKit;
  final int? quantidadeLeva;
  final int? quantidadePaga;
  final List<int>? brindeReferenciaIds;
  final int? quantidadeGatilho;
  final int? quantidadeBrinde;
  final List<PromocaoFaixa>? faixas;
  final int? limiteUnidadesVendidas;
  final int? limiteUsosPorCliente;
  final PeriodoLimiteCliente? periodoLimiteCliente;
  final bool somenteAniversariante;
  final PromocaoCanal canal;
  final bool ativa;
  final bool restringirFormasPagamento;
  final List<PromocaoFormaPagamento> formasPagamento;
  final bool? freteGratisAtivo;
  final double? freteGratisValorMinimo;
  final List<FormaDePagamento> formasDePagamentoDisponiveis;
  final Promocao? promocao;
  final String? erro;
  final PromocaoStep step;

  const PromocaoState({
    this.id,
    this.nome,
    this.descricao,
    this.regras,
    this.dataInicio,
    this.dataFim,
    this.horaInicio,
    this.horaFim,
    this.tipoDesconto = TipoDesconto.percentual,
    this.valorPercentual,
    this.valorDescontoMaximo,
    this.valorFixo,
    this.valorMinimoCompra,
    this.quantidadeMinima,
    this.precoFixo,
    this.tipoEscopo = TipoEscopo.geral,
    this.referenciaIds,
    this.categorias,
    this.excecaoReferenciaIds,
    this.comboKit,
    this.quantidadeLeva,
    this.quantidadePaga,
    this.brindeReferenciaIds,
    this.quantidadeGatilho,
    this.quantidadeBrinde,
    this.faixas,
    this.limiteUnidadesVendidas,
    this.limiteUsosPorCliente,
    this.periodoLimiteCliente,
    this.somenteAniversariante = false,
    this.canal = PromocaoCanal.ambos,
    this.ativa = true,
    this.restringirFormasPagamento = false,
    this.formasPagamento = const [],
    this.freteGratisAtivo,
    this.freteGratisValorMinimo,
    this.formasDePagamentoDisponiveis = const [],
    this.promocao,
    this.erro,
    required this.step,
  });

  PromocaoState.fromModel(
    Promocao origem, {
    PromocaoStep? step,
    this.formasDePagamentoDisponiveis = const [],
  })  : id = origem.id,
        nome = origem.nome,
        descricao = origem.descricao,
        regras = origem.regras,
        dataInicio = origem.dataInicio,
        dataFim = origem.dataFim,
        horaInicio = origem.horaInicio,
        horaFim = origem.horaFim,
        tipoDesconto = origem.tipoDesconto,
        valorPercentual = origem.valorPercentual,
        valorDescontoMaximo = origem.valorDescontoMaximo,
        valorFixo = origem.valorFixo,
        valorMinimoCompra = origem.valorMinimoCompra,
        quantidadeMinima = origem.quantidadeMinima,
        precoFixo = origem.precoFixo,
        tipoEscopo = origem.tipoEscopo,
        referenciaIds = origem.referenciaIds,
        categorias = origem.categorias,
        excecaoReferenciaIds = origem.excecaoReferenciaIds,
        comboKit = origem.comboKit,
        quantidadeLeva = origem.quantidadeLeva,
        quantidadePaga = origem.quantidadePaga,
        brindeReferenciaIds = origem.brindeReferenciaIds,
        quantidadeGatilho = origem.quantidadeGatilho,
        quantidadeBrinde = origem.quantidadeBrinde,
        faixas = origem.faixas,
        limiteUnidadesVendidas = origem.limiteUnidadesVendidas,
        limiteUsosPorCliente = origem.limiteUsosPorCliente,
        periodoLimiteCliente = origem.periodoLimiteCliente,
        somenteAniversariante = origem.somenteAniversariante,
        canal = origem.canal,
        ativa = origem.ativa,
        restringirFormasPagamento = origem.restringirFormasPagamento,
        formasPagamento = origem.formasPagamento,
        freteGratisAtivo = origem.freteGratisAtivo,
        freteGratisValorMinimo = origem.freteGratisValorMinimo,
        promocao = origem,
        erro = null,
        step = step ?? PromocaoStep.editando;

  PromocaoState copyWith({
    String? nome,
    String? descricao,
    String? regras,
    DateTime? dataInicio,
    DateTime? dataFim,
    String? horaInicio,
    String? horaFim,
    TipoDesconto? tipoDesconto,
    double? valorPercentual,
    double? valorDescontoMaximo,
    double? valorFixo,
    double? valorMinimoCompra,
    int? quantidadeMinima,
    double? precoFixo,
    TipoEscopo? tipoEscopo,
    List<int>? referenciaIds,
    List<PromocaoCategoria>? categorias,
    List<int>? excecaoReferenciaIds,
    List<ItemComboKit>? comboKit,
    int? quantidadeLeva,
    int? quantidadePaga,
    List<int>? brindeReferenciaIds,
    int? quantidadeGatilho,
    int? quantidadeBrinde,
    List<PromocaoFaixa>? faixas,
    bool limparEscopo = false,
    int? limiteUnidadesVendidas,
    int? limiteUsosPorCliente,
    PeriodoLimiteCliente? periodoLimiteCliente,
    bool? somenteAniversariante,
    PromocaoCanal? canal,
    bool? ativa,
    bool? restringirFormasPagamento,
    List<PromocaoFormaPagamento>? formasPagamento,
    // true: aplica freteGratisAtivo/ValorMinimo mesmo nulos (herdar/limpar).
    bool definirFreteGratis = false,
    bool? freteGratisAtivo,
    double? freteGratisValorMinimo,
    List<FormaDePagamento>? formasDePagamentoDisponiveis,
    Promocao? promocao,
    String? erro,
    PromocaoStep? step,
  }) {
    return PromocaoState(
      id: id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      regras: regras ?? this.regras,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFim: horaFim ?? this.horaFim,
      tipoDesconto: tipoDesconto ?? this.tipoDesconto,
      valorPercentual: valorPercentual ?? this.valorPercentual,
      valorDescontoMaximo: valorDescontoMaximo ?? this.valorDescontoMaximo,
      valorFixo: valorFixo ?? this.valorFixo,
      valorMinimoCompra: valorMinimoCompra ?? this.valorMinimoCompra,
      quantidadeMinima: quantidadeMinima ?? this.quantidadeMinima,
      precoFixo: precoFixo ?? this.precoFixo,
      tipoEscopo: tipoEscopo ?? this.tipoEscopo,
      referenciaIds: limparEscopo ? null : (referenciaIds ?? this.referenciaIds),
      categorias: limparEscopo ? null : (categorias ?? this.categorias),
      excecaoReferenciaIds: limparEscopo
          ? null
          : (excecaoReferenciaIds ?? this.excecaoReferenciaIds),
      comboKit: limparEscopo ? null : (comboKit ?? this.comboKit),
      quantidadeLeva: limparEscopo ? null : (quantidadeLeva ?? this.quantidadeLeva),
      quantidadePaga: limparEscopo ? null : (quantidadePaga ?? this.quantidadePaga),
      brindeReferenciaIds: limparEscopo ? null : (brindeReferenciaIds ?? this.brindeReferenciaIds),
      quantidadeGatilho: limparEscopo ? null : (quantidadeGatilho ?? this.quantidadeGatilho),
      quantidadeBrinde: limparEscopo ? null : (quantidadeBrinde ?? this.quantidadeBrinde),
      faixas: limparEscopo ? null : (faixas ?? this.faixas),
      limiteUnidadesVendidas:
          limiteUnidadesVendidas ?? this.limiteUnidadesVendidas,
      limiteUsosPorCliente: limiteUsosPorCliente ?? this.limiteUsosPorCliente,
      periodoLimiteCliente: periodoLimiteCliente ?? this.periodoLimiteCliente,
      somenteAniversariante: somenteAniversariante ?? this.somenteAniversariante,
      canal: canal ?? this.canal,
      ativa: ativa ?? this.ativa,
      restringirFormasPagamento:
          restringirFormasPagamento ?? this.restringirFormasPagamento,
      formasPagamento: formasPagamento ?? this.formasPagamento,
      freteGratisAtivo:
          definirFreteGratis ? freteGratisAtivo : this.freteGratisAtivo,
      freteGratisValorMinimo: definirFreteGratis
          ? freteGratisValorMinimo
          : this.freteGratisValorMinimo,
      formasDePagamentoDisponiveis:
          formasDePagamentoDisponiveis ?? this.formasDePagamentoDisponiveis,
      promocao: promocao ?? this.promocao,
      erro: erro,
      step: step ?? this.step,
    );
  }

  @override
  List<Object?> get props => [
        id,
        nome,
        descricao,
        regras,
        dataInicio,
        dataFim,
        horaInicio,
        horaFim,
        tipoDesconto,
        valorPercentual,
        valorDescontoMaximo,
        valorFixo,
        valorMinimoCompra,
        quantidadeMinima,
        precoFixo,
        tipoEscopo,
        referenciaIds,
        categorias,
        excecaoReferenciaIds,
        comboKit,
        quantidadeLeva,
        quantidadePaga,
        brindeReferenciaIds,
        quantidadeGatilho,
        quantidadeBrinde,
        faixas,
        limiteUnidadesVendidas,
        limiteUsosPorCliente,
        periodoLimiteCliente,
        somenteAniversariante,
        canal,
        ativa,
        restringirFormasPagamento,
        formasPagamento,
        freteGratisAtivo,
        freteGratisValorMinimo,
        formasDePagamentoDisponiveis,
        promocao,
        erro,
        step,
      ];
}

enum PromocaoStep {
  inicial,
  carregando,
  editando,
  salvando,
  criado,
  salvo,
  validacaoInvalida,
  falha,
}
