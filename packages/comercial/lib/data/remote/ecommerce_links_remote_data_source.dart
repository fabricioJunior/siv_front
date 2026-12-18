import 'package:comercial/domain/data/remote/i_ecommerce_links_remote_data_source.dart';
import 'package:comercial/domain/models/ecommerce_link.dart';
import 'package:core/remote_data_sourcers.dart';

class EcommerceLinksRemoteDataSource extends RemoteDataSourceBase
    implements IEcommerceLinksRemoteDataSource {
  EcommerceLinksRemoteDataSource({required super.informacoesParaRequest});

  @override
  String get path => '/v1/e-commerce/{id}';

  @override
  Future<List<EcommerceLink>> recuperar(int ecommerceId) async {
    final response = await get(pathParameters: {'id': '$ecommerceId/links'});
    return [
      for (final j in response.body as List)
        EcommerceLink(
          titulo: j['titulo'] as String,
          url: j['url'] as String,
          icone: j['icone'] as String?,
          ativo: j['ativo'] as bool? ?? true,
        ),
    ];
  }

  @override
  Future<void> salvar(int ecommerceId, List<EcommerceLink> links) async {
    await put(
      pathParameters: {'id': '$ecommerceId/links'},
      body: {
        'itens': [
          for (final l in links)
            {
              'titulo': l.titulo.trim(),
              'url': l.url.trim(),
              'icone': l.icone,
              'ativo': l.ativo,
            },
        ],
      },
    );
  }
}
