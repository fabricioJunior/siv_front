import 'package:flutter_test/flutter_test.dart';
import 'package:promocoes/data/remote/dtos/cupom_dto.dart';

void main() {
  test('somentePrimeiraCompra vai e volta no JSON do cupom', () {
    final cupom = CupomDto.fromJson({
      'id': 1,
      'codigo': 'BEMVINDA',
      'dataInicio': '2026-12-01',
      'dataFim': '2026-12-31',
      'tipoDesconto': 'percentual',
      'valorPercentual': '10.00',
      'tipoEscopo': 'geral',
      'somentePrimeiraCompra': true,
      'exibirNoCheckout': true,
    });

    expect(cupom.somentePrimeiraCompra, isTrue);
    expect(cupom.toCreateJson()['exibirNoCheckout'], isTrue);
    expect(cupom.toCreateJson()['somentePrimeiraCompra'], isTrue);
  });
}
