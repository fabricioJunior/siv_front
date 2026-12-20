import 'package:core/bloc_test.dart';
import 'package:entregas/domain/models/frete_gratis.dart';
import 'package:entregas/presentation.dart';
import 'package:entregas/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

class _Listar extends Fake implements ListarConfiguracoesFreteGratis {
  @override
  Future<List<ConfiguracaoFreteGratis>> call() async =>
      [const ConfiguracaoFreteGratis(grupo: 'balcao_pedido')];
}

class _Salvar extends Fake implements SalvarConfiguracaoFreteGratis {
  ConfiguracaoFreteGratis? enviado;
  @override
  Future<void> call(ConfiguracaoFreteGratis c) async => enviado = c;
}

void main() {
  final salvar = _Salvar();
  FreteGratisBloc build() => FreteGratisBloc(_Listar(), salvar);

  blocTest<FreteGratisBloc, FreteGratisState>(
    'ativo sem valor mínimo é recusado e não salva',
    build: build,
    act: (b) => b.add(FreteGratisSalvou(
        const ConfiguracaoFreteGratis(grupo: 'balcao_pedido', ativo: true))),
    expect: () => [
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.falha)
          .having((s) => s.erro, 'erro', contains('valor mínimo')),
    ],
    verify: (_) => expect(salvar.enviado, isNull),
  );

  blocTest<FreteGratisBloc, FreteGratisState>(
    'salva e recarrega',
    build: build,
    act: (b) => b.add(FreteGratisSalvou(const ConfiguracaoFreteGratis(
        grupo: 'balcao_pedido', ativo: true, valorMinimo: 250))),
    expect: () => [
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.salvando),
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.salvo),
    ],
    verify: (_) => expect(salvar.enviado?.valorMinimo, 250),
  );

  test('toJson formata datas e envia nulos', () {
    final j = ConfiguracaoFreteGratis(
      grupo: 'ecommerce_ia',
      ativo: true,
      valorMinimo: 100,
      dataInicio: DateTime(2026, 12, 1),
    ).toJson();
    expect(j['dataInicio'], '2026-12-01');
    expect(j['dataFim'], isNull);
  });
}
