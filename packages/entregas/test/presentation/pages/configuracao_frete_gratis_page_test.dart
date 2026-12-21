import 'package:core/injecoes.dart';
import 'package:entregas/domain/models/frete_gratis.dart';
import 'package:entregas/domain/use_cases/frete_gratis_use_cases.dart';
import 'package:entregas/presentation/blocs/frete_gratis_bloc/frete_gratis_bloc.dart';
import 'package:entregas/presentation/pages/configuracao_frete_gratis_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Listar extends Fake implements ListarConfiguracoesFreteGratis {
  @override
  Future<List<ConfiguracaoFreteGratis>> call() async => [
        const ConfiguracaoFreteGratis(grupo: 'balcao_pedido'),
        const ConfiguracaoFreteGratis(
            grupo: 'ecommerce_ia',
            ativo: true,
            modo: 'percentual_frete',
            percentual: 10,
            volumeAltura: 10,
            volumeLargura: 20,
            volumeComprimento: 30,
            volumePeso: 1.5),
      ];
}

class _Salvar extends Fake implements SalvarConfiguracaoFreteGratis {}

class _Simular extends Fake implements SimularAnuncioFreteGratis {}

void main() {
  testWidgets('modo percentual em 390x844 sem overflow', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    sl.registerFactory<FreteGratisBloc>(
        () => FreteGratisBloc(_Listar(), _Salvar(), _Simular()));
    addTearDown(sl.reset);

    await t.pumpWidget(
        const MaterialApp(home: ConfiguracaoFreteGratisPage()));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Simular'), 300,
        scrollable: find.byType(Scrollable).first);

    expect(find.text('Simular por CEP'), findsOneWidget);
    expect(find.text('Volume de referência'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
