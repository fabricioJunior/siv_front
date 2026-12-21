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

class _Simular extends Fake implements SimularAnuncioFreteGratis {
  @override
  Future<AnuncioFreteGratis> call(String cep) async {
    if (cep == '99999999') throw Exception('falhou');
    return const AnuncioFreteGratis(
        ativo: true,
        valorMinimo: 900,
        freteReferencia: 90,
        cidade: 'São Paulo',
        uf: 'SP');
  }
}

void main() {
  final salvar = _Salvar();
  setUp(() => salvar.enviado = null);
  FreteGratisBloc build() => FreteGratisBloc(_Listar(), salvar, _Simular());

  const pct = ConfiguracaoFreteGratis(
      grupo: 'ecommerce_ia',
      ativo: true,
      modo: 'percentual_frete',
      percentual: 10,
      volumeAltura: 10,
      volumeLargura: 20,
      volumeComprimento: 30,
      volumePeso: 1.5);

  blocTest<FreteGratisBloc, FreteGratisState>(
    'percentual sem volume é recusado',
    build: build,
    act: (b) => b.add(FreteGratisSalvou(ConfiguracaoFreteGratis(
        grupo: 'ecommerce_ia',
        modo: 'percentual_frete',
        percentual: 10,
        volumeAltura: pct.volumeAltura))),
    expect: () => [
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.falha)
          .having((s) => s.erro, 'erro', contains('volume')),
    ],
  );

  blocTest<FreteGratisBloc, FreteGratisState>(
    'percentual completo salva com piso opcional',
    build: build,
    act: (b) => b.add(FreteGratisSalvou(pct)),
    expect: () => [
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.salvando),
      isA<FreteGratisState>()
          .having((s) => s.step, 'step', FreteGratisStep.salvo),
    ],
    verify: (_) {
      expect(salvar.enviado?.toJson()['modo'], 'percentual_frete');
      expect(salvar.enviado?.toJson()['volumePeso'], 1.5);
    },
  );

  blocTest<FreteGratisBloc, FreteGratisState>(
    'simulação com sucesso',
    build: build,
    act: (b) => b.add(FreteGratisSimulou('01310-100')),
    expect: () => [
      isA<FreteGratisState>().having((s) => s.simulando, 'simulando', true),
      isA<FreteGratisState>()
          .having((s) => s.simulacao?.valorMinimo, 'minimo', 900),
    ],
  );

  blocTest<FreteGratisBloc, FreteGratisState>(
    'simulação com erro',
    build: build,
    errors: () => [isA<Exception>()],
    act: (b) => b.add(FreteGratisSimulou('99999999')),
    expect: () => [
      isA<FreteGratisState>().having((s) => s.simulando, 'simulando', true),
      isA<FreteGratisState>()
          .having((s) => s.erroSimulacao, 'erro', isNotNull),
    ],
  );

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
