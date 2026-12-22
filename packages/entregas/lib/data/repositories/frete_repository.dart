import 'package:entregas/domain/data/remote/i_frete_remote_data_source.dart';
import 'package:entregas/domain/data/repositories/i_frete_repository.dart';
import 'package:entregas/domain/models/frete.dart';

class FreteRepository implements IFreteRepository {
  final IFreteRemoteDataSource remoteDataSource;

  FreteRepository({required this.remoteDataSource});

  @override
  Future<ConfiguracaoFrete> getConfiguracao() =>
      remoteDataSource.getConfiguracao();

  @override
  Future<List<TransportadoraFrete>> getTransportadoras() =>
      remoteDataSource.getTransportadoras();

  @override
  Future<AgenciasFrete> getAgencias() => remoteDataSource.getAgencias();

  @override
  Future<void> salvarTransportadoras({
    required bool ativo,
    required List<int> transportadoras,
    required List<int> servicos,
  }) =>
      remoteDataSource.salvarTransportadoras(
        ativo: ativo,
        transportadoras: transportadoras,
        servicos: servicos,
      );

  @override
  Future<void> salvarIntegracao({
    required bool ativo,
    required bool sandbox,
    required String clientId,
    String? clientSecret,
  }) =>
      remoteDataSource.salvarIntegracao(
        ativo: ativo,
        sandbox: sandbox,
        clientId: clientId,
        clientSecret: clientSecret,
      );

  @override
  Future<String> getUrlAutorizacao() => remoteDataSource.getUrlAutorizacao();
}
