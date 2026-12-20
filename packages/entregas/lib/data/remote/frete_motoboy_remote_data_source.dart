import 'package:core/frete_portas.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/domain/data/remote/i_frete_motoboy_remote_data_source.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';

class FreteMotoboyRemoteDataSource extends RemoteDataSourceBase
    implements IFreteMotoboyRemoteDataSource {
  FreteMotoboyRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1/frete-motoboy{path}';

  Map<String, dynamic> _p(String p) => {'path': p};

  @override
  Future<List<TabelaFreteMotoboy>> listarTabelas() async {
    final r = await get(pathParameters: _p('/tabelas'));
    return (r.body as List)
        .map((e) => TabelaFreteMotoboy.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TabelaFreteMotoboy> obterTabela(int id) async {
    final r = await get(pathParameters: _p('/tabelas/$id'));
    return TabelaFreteMotoboy.fromJson(r.body as Map<String, dynamic>);
  }

  @override
  Future<void> salvarTabela({
    int? id,
    required String nome,
    required bool ativo,
    required double adicionalRetorno,
  }) async {
    final body = {'nome': nome, 'ativo': ativo, 'adicionalRetorno': adicionalRetorno};
    if (id == null) {
      await post(pathParameters: _p('/tabelas'), body: body);
    } else {
      await put(pathParameters: _p('/tabelas/$id'), body: body);
    }
  }

  @override
  Future<void> excluirTabela(int id) async {
    await delete(pathParameters: _p('/tabelas/$id'));
  }

  @override
  Future<void> salvarLinha(int tabelaId,
      {int? linhaId, required Map<String, dynamic> dados}) async {
    if (linhaId == null) {
      await post(pathParameters: _p('/tabelas/$tabelaId/linhas'), body: dados);
    } else {
      await put(
          pathParameters: _p('/tabelas/$tabelaId/linhas/$linhaId'), body: dados);
    }
  }

  @override
  Future<void> excluirLinha(int tabelaId, int linhaId) async {
    await delete(pathParameters: _p('/tabelas/$tabelaId/linhas/$linhaId'));
  }

  @override
  Future<List<CanalFreteMotoboy>> listarCanais() async {
    final r = await get(pathParameters: _p('/canais'));
    return (r.body as List)
        .map((e) => CanalFreteMotoboy.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> vincularCanal(String canal, int? tabelaId) async {
    if (tabelaId == null) {
      await delete(pathParameters: _p('/canais/$canal'));
    } else {
      await put(pathParameters: _p('/canais/$canal'), body: {'tabelaId': tabelaId});
    }
  }

  @override
  Future<CotacaoFreteMotoboy?> cotar({
    required String canal,
    String? bairro,
    String? cidade,
    bool retorno = false,
  }) async {
    final r = await post(pathParameters: _p('/cotar'), body: {
      'canal': canal,
      if (bairro != null && bairro.isNotEmpty) 'bairro': bairro,
      if (cidade != null && cidade.isNotEmpty) 'cidade': cidade,
      'retorno': retorno,
    });
    final b = r.body;
    if (b is! Map<String, dynamic> || b['total'] == null) return null;
    double n(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    return CotacaoFreteMotoboy(
      total: n(b['total']),
      valor: n(b['valor']),
      adicionalRetorno: n(b['adicionalRetorno']),
    );
  }
}
