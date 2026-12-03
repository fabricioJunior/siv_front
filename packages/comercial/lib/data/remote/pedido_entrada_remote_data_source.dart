import 'dart:io';

import 'package:comercial/domain/data/remote/i_pedido_entrada_remote_data_source.dart';
import 'package:comercial/domain/models/contagem_em_andamento.dart';
import 'package:comercial/domain/models/pedido_entrada.dart';
import 'package:comercial/domain/models/referencia_esperada.dart';
import 'package:core/remote_data_sourcers.dart';

class PedidoEntradaRemoteDataSource extends RemoteDataSourceBase
    implements IPedidoEntradaRemoteDataSource {
  PedidoEntradaRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1/pedidos{path}';

  EntradaResumo _resumo(dynamic body) =>
      EntradaResumo.fromJson(body as Map<String, dynamic>);

  String _linha(int pedidoId, int linhaId, String acao) =>
      '/$pedidoId/entrada/linhas/$linhaId/$acao';

  @override
  Future<EntradaResumo> importarNfe({
    required String filePath,
    required int tabelaPrecoId,
  }) async {
    final response = await postFile(
      field: 'file',
      bytes: await File(filePath).readAsBytes(),
      fileName: filePath.split(Platform.pathSeparator).last,
      fileType: FileType.other,
      pathParameters: {'path': '/entrada/nfe'},
      body: {'tabelaPrecoId': tabelaPrecoId.toString()},
    );
    return _resumo(response.body);
  }

  @override
  Future<EntradaResumo> criarPorContagem({
    required int pessoaId,
    required int tabelaPrecoId,
    int? funcionarioId,
    String? observacao,
  }) async =>
      _resumo(
        (await post(
          body: {
            'pessoaId': pessoaId,
            'tabelaPrecoId': tabelaPrecoId,
            if (funcionarioId != null) 'funcionarioId': funcionarioId,
            if (observacao != null) 'observacao': observacao,
          },
          pathParameters: {'path': '/entrada/contagem'},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> obter(int pedidoId) async => _resumo(
        (await get(pathParameters: {'path': '/$pedidoId/entrada'})).body,
      );

  @override
  Future<ContagensEmAndamentoPagina> contagensEmAndamento({
    String? busca,
    int? funcionarioId,
    bool minhas = false,
    String? etapa,
    int pagina = 1,
    int tamanho = 30,
  }) async {
    final response = await get(
      pathParameters: {'path': '/entrada/contagens'},
      queryParameters: {
        if (busca != null && busca.trim().isNotEmpty) 'busca': busca.trim(),
        if (funcionarioId != null) 'funcionarioId': funcionarioId.toString(),
        if (minhas) 'minhas': 'true',
        if (etapa != null) 'etapa': etapa,
        'pagina': pagina.toString(),
        'tamanho': tamanho.toString(),
      },
    );
    return ContagensEmAndamentoPagina.fromJson(
      response.body as Map<String, dynamic>,
    );
  }

  @override
  Future<List<ReferenciaEsperada>> obterEsperadas(int pedidoId) async {
    final response = await get(
      pathParameters: {'path': '/$pedidoId/entrada/esperadas'},
    );
    return (response.body as List)
        .map((e) => ReferenciaEsperada.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<EntradaResumo> vincularReferencia(
    int pedidoId,
    int linhaId,
    int referenciaId,
  ) async =>
      _resumo(
        (await put(
          body: {'referenciaId': referenciaId},
          pathParameters: {'path': _linha(pedidoId, linhaId, 'vinculo')},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> preCadastrar(
    int pedidoId,
    int linhaId, {
    required int categoriaId,
    String? nome,
  }) async =>
      _resumo(
        (await post(
          body: {'categoriaId': categoriaId, if (nome != null) 'nome': nome},
          pathParameters: {'path': _linha(pedidoId, linhaId, 'pre-cadastro')},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> ignorar(
    int pedidoId,
    int linhaId,
    bool ignorar,
  ) async =>
      _resumo(
        (await put(
          body: {'ignorar': ignorar},
          pathParameters: {'path': _linha(pedidoId, linhaId, 'ignorar')},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> resolverDivergencia(
    int pedidoId,
    int linhaId,
    String? observacao,
  ) async =>
      _resumo(
        (await put(
          body: {if (observacao != null) 'observacao': observacao},
          pathParameters: {'path': _linha(pedidoId, linhaId, 'divergencia')},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> registrarContagem(
    int pedidoId,
    List<ItemContagem> itens, {
    String? origem,
    String? motivo,
  }) async =>
      _resumo(
        (await put(
          body: {
            'itens': itens.map((i) => i.toJson()).toList(),
            if (origem != null) 'origem': origem,
            if (motivo != null) 'motivo': motivo,
          },
          pathParameters: {'path': '/$pedidoId/entrada/contagem'},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> corrigirContagem(
    int pedidoId,
    int produtoId,
    double para, {
    String? motivo,
    required String origem,
  }) async =>
      _resumo(
        (await post(
          body: {
            'produtoId': produtoId,
            'para': para,
            'origem': origem,
            if (motivo != null) 'motivo': motivo,
          },
          pathParameters: {'path': '/$pedidoId/entrada/contagem/correcoes'},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> decidirDivergencia(
    int pedidoId,
    int produtoId,
    AcaoDivergencia acao, {
    String? observacao,
  }) async =>
      _resumo(
        (await put(
          body: {
            'acao': acao.name,
            if (observacao != null) 'observacao': observacao,
          },
          pathParameters: {
            'path': '/$pedidoId/entrada/divergencias/$produtoId',
          },
        ))
            .body,
      );

  @override
  Future<EntradaResumo> registrarEtiquetas(
    int pedidoId, {
    Map<int, double>? itens,
    bool pular = false,
  }) async =>
      _resumo(
        (await post(
          body: {
            if (itens != null)
              'itens': [
                for (final e in itens.entries)
                  {'produtoId': e.key, 'quantidade': e.value},
              ],
            if (pular) 'pular': true,
          },
          pathParameters: {'path': '/$pedidoId/entrada/etiquetas'},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> registrarContagemLivre(
    int pedidoId,
    List<ItemContagem> itens,
  ) async =>
      _resumo(
        (await put(
          body: {'itens': itens.map((i) => i.toJson()).toList()},
          pathParameters: {'path': '/$pedidoId/entrada/contagem-livre'},
        ))
            .body,
      );

  @override
  Future<EntradaResumo> associarContagemLivre(
    int pedidoId,
    List<int> ids, {
    int? referenciaId,
    int? categoriaId,
    String? nome,
  }) async =>
      _resumo(
        (await post(
          body: {
            'ids': ids,
            if (referenciaId != null) 'referenciaId': referenciaId,
            if (categoriaId != null)
              'preCadastro': {
                'categoriaId': categoriaId,
                if (nome != null) 'nome': nome,
              },
          },
          pathParameters: {
            'path': '/$pedidoId/entrada/contagem-livre/associar',
          },
        ))
            .body,
      );

  @override
  Future<EntradaResumo> desassociarContagemLivre(
    int pedidoId,
    int referenciaId,
    List<ItemContagem> itens,
  ) async =>
      _resumo(
        (await post(
          body: {
            'referenciaId': referenciaId,
            'itens': itens.map((i) => i.toJson()).toList(),
          },
          pathParameters: {
            'path': '/$pedidoId/entrada/contagem-livre/desassociar',
          },
        ))
            .body,
      );

  @override
  Future<EntradaResumo> registrarLeituras(
    int pedidoId,
    Map<int, int> deltas, {
    String? loteId,
    String? motivo,
  }) async =>
      _resumo(
        (await put(
          body: {
            if (loteId != null) 'loteId': loteId,
            if (motivo != null) 'motivo': motivo,
            'itens': [
              for (final e in deltas.entries)
                if (e.value != 0) {'produtoId': e.key, 'quantidade': e.value},
            ],
          },
          pathParameters: {'path': '/$pedidoId/entrada/leituras'},
        ))
            .body,
      );
}
