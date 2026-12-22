import 'package:core/equals.dart';
import 'package:promocoes/domain/models/promocao_forma_pagamento.dart';
import 'package:promocoes/domain/models/regra_desconto.dart';

// Obrigatorio: um sem o outro e erro de validacao no backend (limite de usos
// por cliente no periodo, ex: desconto de aniversario 1x/ano).
enum PeriodoLimiteCliente {
  mes,
  ano;

  static PeriodoLimiteCliente? fromString(String? value) {
    switch (value) {
      case 'mes':
        return PeriodoLimiteCliente.mes;
      case 'ano':
        return PeriodoLimiteCliente.ano;
      default:
        return null;
    }
  }

  String get value {
    switch (this) {
      case PeriodoLimiteCliente.mes:
        return 'mes';
      case PeriodoLimiteCliente.ano:
        return 'ano';
    }
  }
}

enum PromocaoCanal {
  loja,
  ecommerce,
  ambos;

  static PromocaoCanal fromString(String? value) {
    switch (value) {
      case 'loja':
        return PromocaoCanal.loja;
      case 'ecommerce':
        return PromocaoCanal.ecommerce;
      case 'ambos':
      default:
        return PromocaoCanal.ambos;
    }
  }

  String get value {
    switch (this) {
      case PromocaoCanal.loja:
        return 'loja';
      case PromocaoCanal.ecommerce:
        return 'ecommerce';
      case PromocaoCanal.ambos:
        return 'ambos';
    }
  }
}

abstract class Promocao implements Equatable {
  int? get id;
  int? get empresaId;
  String get nome;
  String? get descricao;
  String? get regras;
  DateTime get dataInicio;
  DateTime get dataFim;
  String? get horaInicio;
  String? get horaFim;
  TipoDesconto get tipoDesconto;
  double? get valorPercentual;
  double? get valorDescontoMaximo;
  double? get valorFixo;
  double? get valorMinimoCompra;
  int? get quantidadeMinima;
  double? get precoFixo;
  TipoEscopo get tipoEscopo;
  List<int>? get referenciaIds;
  List<PromocaoCategoria>? get categorias;
  List<int>? get excecaoReferenciaIds;
  List<ItemComboKit>? get comboKit;
  int? get quantidadeLeva;
  int? get quantidadePaga;
  List<int>? get brindeReferenciaIds;
  int? get quantidadeGatilho;
  int? get quantidadeBrinde;
  List<PromocaoFaixa>? get faixas;
  int? get limiteUnidadesVendidas;
  int get unidadesVendidas;
  int? get limiteUsosPorCliente;
  PeriodoLimiteCliente? get periodoLimiteCliente;
  bool get somenteAniversariante;
  PromocaoCanal get canal;
  bool get ativa;
  bool get restringirFormasPagamento;
  List<PromocaoFormaPagamento> get formasPagamento;

  /// null = herda a configuração da empresa; true = liga; false = desativa.
  bool? get freteGratisAtivo;
  double? get freteGratisValorMinimo;
  DateTime? get criadoEm;
  DateTime? get atualizadoEm;

  factory Promocao.create({
    int? id,
    int? empresaId,
    required String nome,
    String? descricao,
    String? regras,
    required DateTime dataInicio,
    required DateTime dataFim,
    String? horaInicio,
    String? horaFim,
    required TipoDesconto tipoDesconto,
    double? valorPercentual,
    double? valorDescontoMaximo,
    double? valorFixo,
    double? valorMinimoCompra,
    int? quantidadeMinima,
    double? precoFixo,
    required TipoEscopo tipoEscopo,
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
    int? limiteUnidadesVendidas,
    int unidadesVendidas,
    int? limiteUsosPorCliente,
    PeriodoLimiteCliente? periodoLimiteCliente,
    bool somenteAniversariante,
    PromocaoCanal canal,
    bool ativa,
    bool restringirFormasPagamento,
    List<PromocaoFormaPagamento> formasPagamento,
    bool? freteGratisAtivo,
    double? freteGratisValorMinimo,
    DateTime? criadoEm,
    DateTime? atualizadoEm,
  }) = _PromocaoImpl;

  @override
  List<Object?> get props => [
        id,
        empresaId,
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
        unidadesVendidas,
        limiteUsosPorCliente,
        periodoLimiteCliente,
        somenteAniversariante,
        canal,
        ativa,
        restringirFormasPagamento,
        formasPagamento,
        freteGratisAtivo,
        freteGratisValorMinimo,
        criadoEm,
        atualizadoEm,
      ];

  @override
  bool? get stringify => true;
}

class _PromocaoImpl implements Promocao {
  @override
  final int? id;
  @override
  final int? empresaId;
  @override
  final String nome;
  @override
  final String? descricao;
  @override
  final String? regras;
  @override
  final DateTime dataInicio;
  @override
  final DateTime dataFim;
  @override
  final String? horaInicio;
  @override
  final String? horaFim;
  @override
  final TipoDesconto tipoDesconto;
  @override
  final double? valorPercentual;
  @override
  final double? valorDescontoMaximo;
  @override
  final double? valorFixo;
  @override
  final double? valorMinimoCompra;
  @override
  final int? quantidadeMinima;
  @override
  final double? precoFixo;
  @override
  final TipoEscopo tipoEscopo;
  @override
  final List<int>? referenciaIds;
  @override
  final List<PromocaoCategoria>? categorias;
  @override
  final List<int>? excecaoReferenciaIds;
  @override
  final List<ItemComboKit>? comboKit;
  @override
  final int? quantidadeLeva;
  @override
  final int? quantidadePaga;
  @override
  final List<int>? brindeReferenciaIds;
  @override
  final int? quantidadeGatilho;
  @override
  final int? quantidadeBrinde;
  @override
  final List<PromocaoFaixa>? faixas;
  @override
  final int? limiteUnidadesVendidas;
  @override
  final int unidadesVendidas;
  @override
  final int? limiteUsosPorCliente;
  @override
  final PeriodoLimiteCliente? periodoLimiteCliente;
  @override
  final bool somenteAniversariante;
  @override
  final PromocaoCanal canal;
  @override
  final bool ativa;
  @override
  final bool restringirFormasPagamento;
  @override
  final List<PromocaoFormaPagamento> formasPagamento;
  @override
  final bool? freteGratisAtivo;
  @override
  final double? freteGratisValorMinimo;
  @override
  final DateTime? criadoEm;
  @override
  final DateTime? atualizadoEm;

  const _PromocaoImpl({
    this.id,
    this.empresaId,
    required this.nome,
    this.descricao,
    this.regras,
    required this.dataInicio,
    required this.dataFim,
    this.horaInicio,
    this.horaFim,
    required this.tipoDesconto,
    this.valorPercentual,
    this.valorDescontoMaximo,
    this.valorFixo,
    this.valorMinimoCompra,
    this.quantidadeMinima,
    this.precoFixo,
    required this.tipoEscopo,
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
    this.unidadesVendidas = 0,
    this.limiteUsosPorCliente,
    this.periodoLimiteCliente,
    this.somenteAniversariante = false,
    this.canal = PromocaoCanal.ambos,
    this.ativa = true,
    this.restringirFormasPagamento = false,
    this.formasPagamento = const [],
    this.freteGratisAtivo,
    this.freteGratisValorMinimo,
    this.criadoEm,
    this.atualizadoEm,
  });

  @override
  List<Object?> get props => [
        id,
        empresaId,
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
        unidadesVendidas,
        limiteUsosPorCliente,
        periodoLimiteCliente,
        somenteAniversariante,
        canal,
        ativa,
        restringirFormasPagamento,
        formasPagamento,
        freteGratisAtivo,
        freteGratisValorMinimo,
        criadoEm,
        atualizadoEm,
      ];

  @override
  bool? get stringify => true;
}
