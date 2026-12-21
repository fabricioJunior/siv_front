import 'package:core/frete_portas.dart';
import 'package:core/sessao.dart';
import 'package:entregas/domain/data/repositories/i_frete_gratis_repository.dart';
import 'package:entregas/domain/models/frete_gratis.dart';

class ListarConfiguracoesFreteGratis {
  final IFreteGratisRepository _r;
  ListarConfiguracoesFreteGratis({required IFreteGratisRepository repository})
      : _r = repository;
  Future<List<ConfiguracaoFreteGratis>> call() => _r.listarConfiguracoes();
}

class SalvarConfiguracaoFreteGratis {
  final IFreteGratisRepository _r;
  SalvarConfiguracaoFreteGratis({required IFreteGratisRepository repository})
      : _r = repository;
  Future<void> call(ConfiguracaoFreteGratis configuracao) =>
      _r.salvarConfiguracao(configuracao);
}

class AvaliarFreteGratis implements PortaAvaliarFreteGratis {
  final IFreteGratisRepository _r;
  AvaliarFreteGratis({required IFreteGratisRepository repository})
      : _r = repository;

  @override
  Future<AvaliacaoFreteGratis?> avaliar({
    required String canal,
    required double valorCompra,
  }) async {
    try {
      return await _r.avaliar(canal: canal, valorCompra: valorCompra);
    } catch (_) {
      return null;
    }
  }
}

class SimularAnuncioFreteGratis {
  final IFreteGratisRepository _r;
  final IAcessoGlobalSessao _sessao;
  SimularAnuncioFreteGratis({
    required IFreteGratisRepository repository,
    required IAcessoGlobalSessao sessao,
  })  : _r = repository,
        _sessao = sessao;

  Future<AnuncioFreteGratis> call(String cep) {
    final empresaId = _sessao.empresaIdDaSessao;
    if (empresaId == null) throw StateError('Empresa não identificada.');
    return _r.anuncio(empresaId: empresaId, cep: cep);
  }
}
