import 'package:comercial/domain/data/repositories/i_ecommerce_links_repository.dart';
import 'package:comercial/domain/models/ecommerce_link.dart';

class SalvarLinksEcommerce {
  final IEcommerceLinksRepository _repository;

  SalvarLinksEcommerce({required IEcommerceLinksRepository repository})
      : _repository = repository;

  Future<void> call(int ecommerceId, List<EcommerceLink> links) =>
      _repository.salvar(ecommerceId, links);
}
