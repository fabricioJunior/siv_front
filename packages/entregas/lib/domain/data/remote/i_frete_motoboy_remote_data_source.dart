import 'package:core/frete_portas.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';

abstract class IFreteMotoboyRemoteDataSource {
  Future<List<TabelaFreteMotoboy>> listarTabelas();
  Future<TabelaFreteMotoboy> obterTabela(int id);
  Future<void> salvarTabela({
    int? id,
    required String nome,
    required bool ativo,
    required double adicionalRetorno,
  });
  Future<void> excluirTabela(int id);
  Future<void> salvarLinha(int tabelaId, {int? linhaId, required Map<String, dynamic> dados});
  Future<void> excluirLinha(int tabelaId, int linhaId);
  Future<List<CanalFreteMotoboy>> listarCanais();
  /// [tabelaId] null desvincula o canal.
  Future<void> vincularCanal(String canal, int? tabelaId);
  Future<CotacaoFreteMotoboy?> cotar({
    required String canal,
    String? bairro,
    String? cidade,
    bool retorno = false,
  });
}
