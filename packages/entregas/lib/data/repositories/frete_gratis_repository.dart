import 'package:core/frete_portas.dart';
import 'package:entregas/domain/data/remote/i_frete_gratis_remote_data_source.dart';
import 'package:entregas/domain/data/repositories/i_frete_gratis_repository.dart';
import 'package:entregas/domain/models/frete_gratis.dart';

class FreteGratisRepository implements IFreteGratisRepository {
  final IFreteGratisRemoteDataSource remoteDataSource;

  FreteGratisRepository({required this.remoteDataSource});

  @override
  Future<List<ConfiguracaoFreteGratis>> listarConfiguracoes() =>
      remoteDataSource.listarConfiguracoes();

  @override
  Future<void> salvarConfiguracao(ConfiguracaoFreteGratis configuracao) =>
      remoteDataSource.salvarConfiguracao(configuracao);

  @override
  Future<AvaliacaoFreteGratis> avaliar({
    required String canal,
    required double valorCompra,
  }) =>
      remoteDataSource.avaliar(canal: canal, valorCompra: valorCompra);

  @override
  Future<AnuncioFreteGratis> anuncio({
    required int empresaId,
    required String cep,
  }) =>
      remoteDataSource.anuncio(empresaId: empresaId, cep: cep);
}
