import 'package:entregas/domain/data/repositories/i_frete_repository.dart';
import 'package:entregas/domain/models/frete.dart';

class ListarAgenciasFrete {
  final IFreteRepository _repository;

  ListarAgenciasFrete({required IFreteRepository repository})
      : _repository = repository;

  /// Falha na consulta não bloqueia a tela: retorna null (sem sugestões).
  Future<AgenciasFrete?> call() async {
    try {
      return await _repository.getAgencias();
    } catch (_) {
      return null;
    }
  }
}
