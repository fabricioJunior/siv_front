import 'package:comercial/data/remote/dtos/pedido_dto.dart';
import 'package:comercial/domain/models/pedido.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lê transportadora e modalidade da cotação gravada no pedido', () {
    PedidoDto dto(Map<String, dynamic> extra) =>
        PedidoDto.fromJson({'modalidadeEntrega': 'entrega', ...extra});

    expect(
      dto({
        'freteCotacaoRaw': {'carrier': 'Correios', 'service': 'SEDEX'},
      }).freteEscolhido,
      'Correios · SEDEX',
    );
    expect(dto({'freteProvider': 'motoboy'}).transportadora, 'Motoboy');
    expect(dto({}).freteEscolhido, isNull);
  });
}
