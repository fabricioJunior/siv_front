import 'package:core/frete_portas.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/domain/data/remote/i_frete_gratis_remote_data_source.dart';
import 'package:entregas/domain/models/frete_gratis.dart';

class FreteGratisRemoteDataSource extends RemoteDataSourceBase
    implements IFreteGratisRemoteDataSource {
  FreteGratisRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1/frete-gratis{path}';

  @override
  Future<List<ConfiguracaoFreteGratis>> listarConfiguracoes() async {
    final r = await get(pathParameters: {'path': '/configuracao'});
    return (r.body as List)
        .map((e) => ConfiguracaoFreteGratis.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> salvarConfiguracao(ConfiguracaoFreteGratis c) async {
    await put(
      pathParameters: {'path': '/configuracao/${c.grupo}'},
      body: c.toJson(),
    );
  }

  @override
  Future<AvaliacaoFreteGratis> avaliar({
    required String canal,
    required double valorCompra,
  }) async {
    final r = await get(
      pathParameters: {'path': '/avaliar'},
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
}
