part of 'promocao_bloc.dart';

abstract class PromocaoEvent {}

class PromocaoIniciou extends PromocaoEvent {
  final int? idPromocao;

  PromocaoIniciou({this.idPromocao});
}

class PromocaoCampoAlterado extends PromocaoEvent {
  final String? nome;
  final String? descricao;
  final String? regras;
  final DateTime? dataInicio;
  final DateTime? dataFim;
  final String? horaInicio;
  final String? horaFim;
  final TipoDesconto? tipoDesconto;
  final double? valorPercentual;
  final double? valorDescontoMaximo;
  final double? valorFixo;
  final double? valorMinimoCompra;
  final int? quantidadeMinima;
  final double? precoFixo;
  final TipoEscopo? tipoEscopo;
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
  final bool? somenteAniversariante;
  final PromocaoCanal? canal;
  final bool? ativa;
  final bool? restringirFormasPagamento;
  final List<PromocaoFormaPagamento>? formasPagamento;
  // true quando o tipoEscopo mudou -- limpa os campos do escopo anterior
  // (referenciaIds/categorias/comboKit/quantidadeLeva/quantidadePaga) em vez de manter
  // valores que nao fazem mais sentido pro novo tipoEscopo.
  final bool limparEscopo;

  PromocaoCampoAlterado({
    this.nome,
    this.descricao,
    this.regras,
    this.dataInicio,
    this.dataFim,
    this.horaInicio,
    this.horaFim,
    this.tipoDesconto,
    this.valorPercentual,
    this.valorDescontoMaximo,
    this.valorFixo,
    this.valorMinimoCompra,
    this.quantidadeMinima,
    this.precoFixo,
    this.tipoEscopo,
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
    this.somenteAniversariante,
    this.canal,
    this.ativa,
    this.restringirFormasPagamento,
    this.formasPagamento,
    this.limparEscopo = false,
  });
}

// Substitui os dois campos de frete grátis (nulos são válidos: herdar/sem mínimo).
class PromocaoFreteGratisAlterado extends PromocaoEvent {
  final bool? ativo;
  final double? valorMinimo;

  PromocaoFreteGratisAlterado({this.ativo, this.valorMinimo});
}

class PromocaoSalvou extends PromocaoEvent {}
