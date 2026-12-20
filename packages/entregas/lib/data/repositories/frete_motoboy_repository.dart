import 'package:core/frete_portas.dart';
import 'package:entregas/domain/data/remote/i_frete_motoboy_remote_data_source.dart';
import 'package:entregas/domain/data/repositories/i_frete_motoboy_repository.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';

class FreteMotoboyRepository implements IFreteMotoboyRepository {
  final IFreteMotoboyRemoteDataSource remoteDataSource;

  FreteMotoboyRepository({required this.remoteDataSource});

  @override
  Future<List<TabelaFreteMotoboy>> listarTabelas() =>
      remoteDataSource.listarTabelas();

  @override
  Future<TabelaFreteMotoboy> obterTabela(int id) =>
      remoteDataSource.obterTabela(id);

  @override
  Future<void> salvarTabela({
    int? id,
    required String nome,
    required bool ativo,
    required double adicionalRetorno,
  }) =>
      remoteDataSource.salvarTabela(
        id: id,
        nome: nome,
        ativo: ativo,
        adicionalRetorno: adicionalRetorno,
      );

  @override
  Future<void> excluirTabela(int id) => remoteDataSource.excluirTabela(id);

  @override
  Future<void> salvarLinha(int tabelaId,
          {int? linhaId, required Map<String, dynamic> dados}) =>
      remoteDataSource.salvarLinha(tabelaId, linhaId: linhaId, dados: dados);

  @override
  Future<void> excluirLinha(int tabelaId, int linhaId) =>
      remoteDataSource.excluirLinha(tabelaId, linhaId);

  @override
  Future<List<CanalFreteMotoboy>> listarCanais() =>
      remoteDataSource.listarCanais();

  @override
  Future<void> vincularCanal(String canal, int? tabelaId) =>
      remoteDataSource.vincularCanal(canal, tabelaId);

  @override
  Future<CotacaoFreteMotoboy?> cotar({
    required String canal,
    String? bairro,
    String? cidade,
    bool retorno = false,
  }) =>
      remoteDataSource.cotar(
        canal: canal,
        bairro: bairro,
        cidade: cidade,
        retorno: retorno,
      );
}
