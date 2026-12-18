import 'package:comercial/domain/data/remote/i_ecommerce_links_remote_data_source.dart';
import 'package:comercial/domain/data/repositories/i_ecommerce_links_repository.dart';
import 'package:comercial/domain/models/ecommerce_link.dart';

class EcommerceLinksRepository implements IEcommerceLinksRepository {
  final IEcommerceLinksRemoteDataSource remoteDataSource;

  EcommerceLinksRepository({required this.remoteDataSource});

  @override
  Future<List<EcommerceLink>> recuperar(int ecommerceId) =>
      remoteDataSource.recuperar(ecommerceId);

  @override
  Future<void> salvar(int ecommerceId, List<EcommerceLink> links) =>
      remoteDataSource.salvar(ecommerceId, links);
}
