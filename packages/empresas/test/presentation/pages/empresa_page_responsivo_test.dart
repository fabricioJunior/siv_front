import 'package:core/injecoes.dart';
import 'package:core/tema.dart';
import 'package:empresas/presentation.dart';
import 'package:empresas/presentation/blocs/empresa_bloc/empresa_bloc.dart';
import 'package:empresas/use_cases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockCriar extends Mock implements CriarEmpresa {}

class _MockRecuperar extends Mock implements RecuperarEmpresa {}

class _MockSalvar extends Mock implements SalvarEmpresa {}

class _MockTerminais extends Mock implements RecuperarTerminais {}

class _MockDesativar extends Mock implements DesativarTerminal {}

Future<void> _pump(WidgetTester t, Size tamanho) async {
  t.view.physicalSize = tamanho;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await sl.reset();
  sl.registerFactory(
    () => EmpresaBloc(_MockCriar(), _MockRecuperar(), _MockSalvar()),
  );
  sl.registerFactory(() => TerminaisBloc(_MockTerminais(), _MockDesativar()));
  addTearDown(sl.reset);
  await t.pumpWidget(MaterialApp(theme: SivTheme.tema, home: const EmpresaPage()));
  await t.pumpAndSettle();
}

void semOverflow(WidgetTester t, [String? motivo]) {
  Object? e;
  while ((e = t.takeException()) != null) {
    expect(e.toString(), isNot(contains('overflowed')), reason: motivo);
  }
}

void main() {
  testWidgets('mobile 390: sem overflow, seletor de seção no lugar da barra', (
    t,
  ) async {
    await _pump(t, const Size(390, 844));
    semOverflow(t);
    expect(find.byKey(const Key('secao_empresa_dropdown')), findsOneWidget);
    for (final s in ['Endereço', 'Contato e fiscal', 'Terminais']) {
      await t.tap(find.byKey(const Key('secao_empresa_dropdown')));
      await t.pumpAndSettle();
      await t.tap(find.text(s).last);
      await t.pumpAndSettle();
      semOverflow(t, s);
    }
  });

  testWidgets('desktop 1280: mantém barra lateral', (t) async {
    await _pump(t, const Size(1280, 800));
    semOverflow(t);
    expect(find.byKey(const Key('secao_empresa_dropdown')), findsNothing);
    expect(find.text('Config. fiscal'), findsOneWidget);
  });
}
