import 'package:core/frete_portas.dart';
import 'package:entregas/domain/data/repositories/i_frete_motoboy_repository.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';

class ListarTabelasFreteMotoboy {
  final IFreteMotoboyRepository _r;
  ListarTabelasFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<List<TabelaFreteMotoboy>> call() => _r.listarTabelas();
}

class ObterTabelaFreteMotoboy {
  final IFreteMotoboyRepository _r;
  ObterTabelaFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<TabelaFreteMotoboy> call(int id) => _r.obterTabela(id);
}

class SalvarTabelaFreteMotoboy {
  final IFreteMotoboyRepository _r;
  SalvarTabelaFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<void> call({
    int? id,
    required String nome,
    required bool ativo,
    required double adicionalRetorno,
  }) =>
      _r.salvarTabela(
        id: id,
        nome: nome,
        ativo: ativo,
        adicionalRetorno: adicionalRetorno,
      );
}

class ExcluirTabelaFreteMotoboy {
  final IFreteMotoboyRepository _r;
  ExcluirTabelaFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<void> call(int id) => _r.excluirTabela(id);
}

class SalvarLinhaFreteMotoboy {
  final IFreteMotoboyRepository _r;
  SalvarLinhaFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<void> call(int tabelaId,
          {int? linhaId, required Map<String, dynamic> dados}) =>
      _r.salvarLinha(tabelaId, linhaId: linhaId, dados: dados);
}

class ExcluirLinhaFreteMotoboy {
  final IFreteMotoboyRepository _r;
  ExcluirLinhaFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<void> call(int tabelaId, int linhaId) =>
      _r.excluirLinha(tabelaId, linhaId);
}

class ListarCanaisFreteMotoboy {
  final IFreteMotoboyRepository _r;
  ListarCanaisFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<List<CanalFreteMotoboy>> call() => _r.listarCanais();
}

class VincularCanalFreteMotoboy {
  final IFreteMotoboyRepository _r;
  VincularCanalFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;
  Future<void> call(String canal, int? tabelaId) =>
      _r.vincularCanal(canal, tabelaId);
}

class CotarFreteMotoboy implements PortaCotarFreteMotoboy {
  final IFreteMotoboyRepository _r;
  CotarFreteMotoboy({required IFreteMotoboyRepository repository})
      : _r = repository;

  @override
  Future<CotacaoFreteMotoboy?> cotar({
    required String canal,
    String? bairro,
    String? cidade,
    bool retorno = false,
  }) =>
      _r.cotar(canal: canal, bairro: bairro, cidade: cidade, retorno: retorno);
}
