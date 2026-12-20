class CotacaoFreteMotoboy {
  final double total;
  final double valor;
  final double adicionalRetorno;

  const CotacaoFreteMotoboy({
    required this.total,
    required this.valor,
    required this.adicionalRetorno,
  });
}

/// Cotação de frete por motoboy. `canal`: balcao | pedido | ecommerce.
/// Retorna null quando não há tabela/cobertura para o canal.
abstract class PortaCotarFreteMotoboy {
  Future<CotacaoFreteMotoboy?> cotar({
    required String canal,
    String? bairro,
    String? cidade,
    bool retorno = false,
  });
}
