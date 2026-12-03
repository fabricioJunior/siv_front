import 'package:comercial/domain/models/contagem_em_andamento.dart';
import 'package:comercial/domain/models/pedido_entrada.dart';
import 'package:comercial/domain/models/referencia_esperada.dart';

abstract class IPedidoEntradaRemoteDataSource {
  Future<EntradaResumo> importarNfe({
    required String filePath,
    required int tabelaPrecoId,
  });

  Future<EntradaResumo> criarPorContagem({
    required int pessoaId,
    required int tabelaPrecoId,
    int? funcionarioId,
    String? observacao,
  });

  /// Contagens abertas (não faturadas/encerradas/canceladas), mais recentes primeiro.
  Future<ContagensEmAndamentoPagina> contagensEmAndamento({
    String? busca,
    int? funcionarioId,
    bool minhas = false,
    String? etapa,
    int pagina = 1,
    int tamanho = 30,
  });

  Future<EntradaResumo> obter(int pedidoId);

  /// Referências esperadas do fornecedor da entrada (com foto).
  Future<List<ReferenciaEsperada>> obterEsperadas(int pedidoId);

  Future<EntradaResumo> vincularReferencia(
    int pedidoId,
    int linhaId,
    int referenciaId,
  );

  Future<EntradaResumo> preCadastrar(
    int pedidoId,
    int linhaId, {
    required int categoriaId,
    String? nome,
  });

  Future<EntradaResumo> ignorar(int pedidoId, int linhaId, bool ignorar);

  Future<EntradaResumo> resolverDivergencia(
    int pedidoId,
    int linhaId,
    String? observacao,
  );

  /// [origem] (contagem|conferencia|revisao|edicao) e [motivo] vão pra auditoria.
  Future<EntradaResumo> registrarContagem(
    int pedidoId,
    List<ItemContagem> itens, {
    String? origem,
    String? motivo,
  });

  /// Corrige o contado de um produto (422 se [para] < lido).
  Future<EntradaResumo> corrigirContagem(
    int pedidoId,
    int produtoId,
    double para, {
    String? motivo,
    required String origem,
  });

  Future<EntradaResumo> decidirDivergencia(
    int pedidoId,
    int produtoId,
    AcaoDivergencia acao, {
    String? observacao,
  });

  /// Registra etiquetas impressas (produtoId -> quantidade) ou o passo pulado.
  Future<EntradaResumo> registrarEtiquetas(
    int pedidoId, {
    Map<int, double>? itens,
    bool pular = false,
  });

  Future<EntradaResumo> registrarContagemLivre(
    int pedidoId,
    List<ItemContagem> itens,
  );

  /// Informar [referenciaId] OU [categoriaId] (pré-cadastro com [nome]).
  Future<EntradaResumo> associarContagemLivre(
    int pedidoId,
    List<int> ids, {
    int? referenciaId,
    int? categoriaId,
    String? nome,
  });

  /// Desfaz a associação: [itens] (descrição + cor + tamanho + estampa +
  /// quantidade) voltam a ser contagem sem referência.
  Future<EntradaResumo> desassociarContagemLivre(
    int pedidoId,
    int referenciaId,
    List<ItemContagem> itens,
  );

  /// Conferência em lote: [deltas] (produtoId -> variação do lido; negativo
  /// remove). Uma chamada, uma transação no servidor.
  Future<EntradaResumo> registrarLeituras(
    int pedidoId,
    Map<int, int> deltas, {
    String? loteId,
    String? motivo,
  });
}
