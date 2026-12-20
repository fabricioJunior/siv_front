import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/data/remote/dtos/frete_dto.dart';
import 'package:entregas/domain/data/remote/i_frete_remote_data_source.dart';
import 'package:entregas/domain/models/frete.dart';

class FreteRemoteDataSource extends RemoteDataSourceBase
    implements IFreteRemoteDataSource {
  FreteRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1/integracoes-frete{path}';

  @override
  Future<ConfiguracaoFrete> getConfiguracao() async {
    final response = await get(pathParameters: {'path': '/configuracao'});
    return ConfiguracaoFreteDto.fromJson(response.body as Map<String, dynamic>);
  }

  @override
  Future<List<TransportadoraFrete>> getTransportadoras() async {
    final response = await get(pathParameters: {'path': '/transportadoras'});
    return (response.body as List<dynamic>).map((j) {
      final m = j as Map<String, dynamic>;
      return TransportadoraFrete(
        id: (m['id'] as num).toInt(),
        nome: m['nome'] as String,
        servicos: ((m['servicos'] as List<dynamic>?) ?? const [])
            .map((s) => ServicoFrete(
                  id: ((s as Map<String, dynamic>)['id'] as num).toInt(),
                  nome: s['nome'] as String,
                ))
            .toList(),
      );
    }).toList();
  }

  @override
  Future<AgenciasFrete> getAgencias() async {
    final response =
        await get(pathParameters: {'path': '/transportadoras/agencias'});
    final b = response.body as Map<String, dynamic>;
    return AgenciasFrete(
      cidade: b['cidade'] as String?,
      uf: b['uf'] as String?,
      porTransportadora: {
        for (final t in (b['transportadoras'] as List<dynamic>? ?? const []))
          ((t as Map<String, dynamic>)['id'] as num).toInt():
              (t['agencias'] as num?)?.toInt(),
      },
    );
  }

  @override
  Future<void> salvarTransportadoras({
    required bool ativo,
    required List<int> transportadoras,
    required List<int> servicos,
  }) async {
    await post(
      pathParameters: {'path': '/configuracao'},
      body: {
        'provider': 'melhor_envio',
        'ativo': ativo,
        'configuracao': {
          'transportadoras': transportadoras,
          'servicos': servicos,
        },
      },
    );
  }

  @override
  Future<void> salvarIntegracao({
    required bool ativo,
    required bool sandbox,
    required String clientId,
    String? clientSecret,
  }) async {
    await post(
      pathParameters: {'path': '/configuracao'},
      body: {
        'provider': 'melhor_envio',
        'ativo': ativo,
        'configuracao': {
          'clientId': clientId,
          'sandbox': sandbox,
          if (clientSecret != null) 'clientSecret': clientSecret,
        },
      },
    );
  }

  @override
  Future<String> getUrlAutorizacao() async {
    final response = await get(pathParameters: {'path': '/autorizar-url'});
    return (response.body as Map<String, dynamic>)['url'] as String;
  }
}
