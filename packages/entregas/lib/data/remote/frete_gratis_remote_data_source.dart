import 'package:core/frete_portas.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/domain/data/remote/i_frete_gratis_remote_data_source.dart';
import 'package:entregas/domain/models/frete_gratis.dart';

class FreteGratisRemoteDataSource extends RemoteDataSourceBase
    implements IFreteGratisRemoteDataSource {
  FreteGratisRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1{path}';

  @override
  Future<List<ConfiguracaoFreteGratis>> listarConfiguracoes() async {
    final r = await get(pathParameters: {'path': '/frete-gratis/configuracao'});
    return (r.body as List)
        .map((e) => ConfiguracaoFreteGratis.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> salvarConfiguracao(ConfiguracaoFreteGratis c) async {
    await put(
      pathParameters: {'path': '/frete-gratis/configuracao/${c.grupo}'},
      body: c.toJson(),
    );
  }

  @override
  Future<AvaliacaoFreteGratis> avaliar({
    required String canal,
    required double valorCompra,
  }) async {
    final r = await get(
      pathParameters: {'path': '/frete-gratis/avaliar'},
      queryParameters: {'canal': canal, 'valorCompra': '$valorCompra'},
    );
    final b = r.body as Map<String, dynamic>;
    double? n(Object? v) => v is num ? v.toDouble() : null;
    return AvaliacaoFreteGratis(
      gratis: b['gratis'] == true,
      valorMinimo: n(b['valorMinimo']),
      falta: n(b['falta']),
    );
  }

  @override
  Future<AnuncioFreteGratis> anuncio({
    required int empresaId,
    required String cep,
  }) async {
    final r = await get(
      // A API usa a empresa do login; o id da empresa não é o id do e-commerce.
      pathParameters: {'path': '/frete-gratis/simular'},
      queryParameters: {'cep': cep},
    );
    return AnuncioFreteGratis.fromJson(r.body as Map<String, dynamic>);
  }
}
