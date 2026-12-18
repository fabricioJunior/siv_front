import 'package:comercial/domain/data/repositories/i_ecommerce_links_repository.dart';
import 'package:comercial/domain/models/ecommerce_link.dart';

class RecuperarLinksEcommerce {
  final IEcommerceLinksRepository _repository;

  RecuperarLinksEcommerce({required IEcommerceLinksRepository repository})
      : _repository = repository;

  Future<List<EcommerceLink>> call(int ecommerceId) =>
      _repository.recuperar(ecommerceId);
}
