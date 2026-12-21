import 'package:comercial/data/remote/dtos/ecommerce_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aceitaEntregaSemFrete ausente vira false', () {
    final dto = EcommerceDto.fromJson({'empresaId': 1, 'titulo': 'x'});
    expect(dto.aceitaEntregaSemFrete, false);
  });

  test('parse e serialização com o campo', () {
    final dto = EcommerceDto.fromJson(
        {'empresaId': 1, 'titulo': 'x', 'aceitaEntregaSemFrete': true});
    expect(dto.aceitaEntregaSemFrete, true);
    expect(dto.toJson()['aceitaEntregaSemFrete'], true);
    expect(EcommerceDto(empresaId: 1, titulo: 'x').toJson()['aceitaEntregaSemFrete'], false);
  });
}
