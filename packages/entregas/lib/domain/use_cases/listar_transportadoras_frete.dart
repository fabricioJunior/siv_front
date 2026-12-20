import 'package:entregas/domain/data/repositories/i_frete_repository.dart';
import 'package:entregas/domain/models/frete.dart';

class ListarTransportadorasFrete {
  final IFreteRepository _repository;

  ListarTransportadorasFrete({required IFreteRepository repository})
      : _repository = repository;

  Future<List<TransportadoraFrete>> call() => _repository.getTransportadoras();
}
