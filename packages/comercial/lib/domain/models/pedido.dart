import 'package:core/equals.dart';

abstract class Pedido implements Equatable {
  int? get id;
  int? get pessoaId;
  int? get funcionarioId;
  int? get tabelaPrecoId;
  DateTime? get dataBasePagamento;
  int? get parcelas;
  int? get intervalo;
  DateTime? get previsaoDeFaturamento;
  DateTime? get previsaoDeEntrega;
  String? get tipo;
  bool? get fiscal;
  String? get observacao;
  String? get situacao;
  String? get motivoCancelamento;
  DateTime? get criadoEm;
  DateTime? get atualizadoEm;
  String? get modalidadeEntrega;
  int? get enderecoEntregaId;
  String? get situacaoPagamento;
  String? get situacaoEntrega;
  int? get pedidoOrigemId;
  double? get valorTaxaEntrega;
  double? get desconto;
  String? get pessoaNome;
  String? get funcionarioNome;
  String? get tabelaPrecoNome;
  double? get valorTotal;
  String? get origem;
  int? get romaneioId;
  String? get empresaNome;
  String? get empresaCnpj;
  DateTime? get retiradoEm;
  DateTime? get conferidoEm;
  bool get exigeCodigoRetirada;

  /// Código de retirada que o backend libera ao operador por 1h após o encerramento (sem janela = null).
  String? get codigoRetiradaVisivelParaOperador;
  bool get pagamentoNaEntrega;
  // Frete escolhido no checkout (cotação gravada no pedido); nulos sem transportadora.
  String? get transportadora;
  String? get modalidadeFrete;

  factory Pedido.create({
    int? id,
    int? pessoaId,
    int? funcionarioId,
    int? tabelaPrecoId,
    DateTime? dataBasePagamento,
    int? parcelas,
    int? intervalo,
    DateTime? previsaoDeFaturamento,
    DateTime? previsaoDeEntrega,
    String? tipo,
    bool? fiscal,
    String? observacao,
    String? situacao,
    String? motivoCancelamento,
    DateTime? criadoEm,
    DateTime? atualizadoEm,
    String? modalidadeEntrega,
    int? enderecoEntregaId,
    String? situacaoPagamento,
    String? situacaoEntrega,
    int? pedidoOrigemId,
    double? valorTaxaEntrega,
    double? desconto,
    String? pessoaNome,
    String? funcionarioNome,
    String? tabelaPrecoNome,
    double? valorTotal,
    String? origem,
    int? romaneioId,
    String? empresaNome,
    String? empresaCnpj,
    DateTime? retiradoEm,
    DateTime? conferidoEm,
    bool exigeCodigoRetirada,
    String? codigoRetiradaVisivelParaOperador,
    bool pagamentoNaEntrega,
    String? transportadora,
    String? modalidadeFrete,
  }) = _PedidoImpl;

  @override
  List<Object?> get props => [
        id,
        pessoaId,
        funcionarioId,
        tabelaPrecoId,
        dataBasePagamento,
        parcelas,
        intervalo,
        previsaoDeFaturamento,
        previsaoDeEntrega,
        tipo,
        fiscal,
        observacao,
        situacao,
        motivoCancelamento,
        criadoEm,
        atualizadoEm,
        modalidadeEntrega,
        enderecoEntregaId,
        situacaoPagamento,
        situacaoEntrega,
        pedidoOrigemId,
        valorTaxaEntrega,
        desconto,
        pessoaNome,
        funcionarioNome,
        tabelaPrecoNome,
        valorTotal,
        origem,
        romaneioId,
        empresaNome,
        empresaCnpj,
        retiradoEm,
        conferidoEm,
        exigeCodigoRetirada,
        codigoRetiradaVisivelParaOperador,
        pagamentoNaEntrega,
        transportadora,
        modalidadeFrete,
      ];

  @override
  bool? get stringify => true;
}

class _PedidoImpl implements Pedido {
  @override
  final int? id;
  @override
  final int? pessoaId;
  @override
  final int? funcionarioId;
  @override
  final int? tabelaPrecoId;
  @override
  final DateTime? dataBasePagamento;
  @override
  final int? parcelas;
  @override
  final int? intervalo;
  @override
  final DateTime? previsaoDeFaturamento;
  @override
  final DateTime? previsaoDeEntrega;
  @override
  final String? tipo;
  @override
  final bool? fiscal;
  @override
  final String? observacao;
  @override
  final String? situacao;
  @override
  final String? motivoCancelamento;
  @override
  final DateTime? criadoEm;
  @override
  final DateTime? atualizadoEm;
  @override
  final String? modalidadeEntrega;
  @override
  final int? enderecoEntregaId;
  @override
  final String? situacaoPagamento;
  @override
  final String? situacaoEntrega;
  @override
  final int? pedidoOrigemId;
  @override
  final double? valorTaxaEntrega;
  @override
  final double? desconto;
  @override
  final String? pessoaNome;
  @override
  final String? funcionarioNome;
  @override
  final String? tabelaPrecoNome;
  @override
  final double? valorTotal;
  @override
  final String? origem;
  @override
  final int? romaneioId;
  @override
  final String? empresaNome;
  @override
  final String? empresaCnpj;
  @override
  final DateTime? retiradoEm;
  @override
  final DateTime? conferidoEm;
  @override
  final bool exigeCodigoRetirada;
  @override
  final String? codigoRetiradaVisivelParaOperador;
  @override
  final bool pagamentoNaEntrega;
  @override
  final String? transportadora;
  @override
  final String? modalidadeFrete;

  const _PedidoImpl({
    this.id,
    this.pessoaId,
    this.funcionarioId,
    this.tabelaPrecoId,
    this.dataBasePagamento,
    this.parcelas,
    this.intervalo,
    this.previsaoDeFaturamento,
    this.previsaoDeEntrega,
    this.tipo,
    this.fiscal,
    this.observacao,
    this.situacao,
    this.motivoCancelamento,
    this.criadoEm,
    this.atualizadoEm,
    this.modalidadeEntrega,
    this.enderecoEntregaId,
    this.situacaoPagamento,
    this.situacaoEntrega,
    this.pedidoOrigemId,
    this.valorTaxaEntrega,
    this.desconto,
    this.pessoaNome,
    this.funcionarioNome,
    this.tabelaPrecoNome,
    this.valorTotal,
    this.origem,
    this.romaneioId,
    this.empresaNome,
    this.empresaCnpj,
    this.retiradoEm,
    this.conferidoEm,
    this.exigeCodigoRetirada = true,
    this.codigoRetiradaVisivelParaOperador,
    this.pagamentoNaEntrega = false,
    this.transportadora,
    this.modalidadeFrete,
  });

  @override
  List<Object?> get props => [
        id,
        pessoaId,
        funcionarioId,
        tabelaPrecoId,
        dataBasePagamento,
        parcelas,
        intervalo,
        previsaoDeFaturamento,
        previsaoDeEntrega,
        tipo,
        fiscal,
        observacao,
        situacao,
        motivoCancelamento,
        criadoEm,
        atualizadoEm,
        modalidadeEntrega,
        enderecoEntregaId,
        situacaoPagamento,
        situacaoEntrega,
        pedidoOrigemId,
        valorTaxaEntrega,
        desconto,
        pessoaNome,
        funcionarioNome,
        tabelaPrecoNome,
        valorTotal,
        origem,
        romaneioId,
        empresaNome,
        empresaCnpj,
        retiradoEm,
        conferidoEm,
        exigeCodigoRetirada,
        codigoRetiradaVisivelParaOperador,
        pagamentoNaEntrega,
        transportadora,
        modalidadeFrete,
      ];

  @override
  bool? get stringify => true;
}

extension PedidoFrete on Pedido {
  /// "Correios · SEDEX" de um pedido de entrega; null na retirada ou sem cotação.
  String? get freteEscolhido {
    if (modalidadeEntrega != 'entrega') return null;
    final partes = [transportadora, modalidadeFrete].whereType<String>();
    return partes.isEmpty ? null : partes.join(' · ');
  }
}
