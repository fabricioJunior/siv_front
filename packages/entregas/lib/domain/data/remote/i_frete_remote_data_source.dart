import 'package:entregas/domain/models/frete.dart';

abstract class IFreteRemoteDataSource {
  Future<ConfiguracaoFrete> getConfiguracao();

  Future<List<TransportadoraFrete>> getTransportadoras();

  Future<AgenciasFrete> getAgencias();

  Future<void> salvarTransportadoras({
    required bool ativo,
    required List<int> transportadoras,
    required List<int> servicos,
  });

  Future<void> salvarIntegracao({
    required bool ativo,
    required bool sandbox,
    required String clientId,
    String? clientSecret,
  });

  Future<String> getUrlAutorizacao();
}
