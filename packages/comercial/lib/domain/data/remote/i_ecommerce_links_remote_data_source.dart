import 'package:comercial/domain/models/ecommerce_link.dart';

abstract class IEcommerceLinksRemoteDataSource {
  Future<List<EcommerceLink>> recuperar(int ecommerceId);

  /// Substitui o conjunto; a posição em [links] vira a ordem.
  Future<void> salvar(int ecommerceId, List<EcommerceLink> links);
}
