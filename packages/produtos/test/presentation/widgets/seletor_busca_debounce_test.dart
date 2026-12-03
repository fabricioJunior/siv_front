import 'package:core/injecoes.dart';
import 'package:core/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:produtos/data/remote/dtos/cor_dto.dart';
import 'package:produtos/domain/data/repositorios/i_cores_repository.dart';
import 'package:produtos/models.dart';
import 'package:produtos/presentantion/blocs/cores_bloc/cores_bloc.dart';
import 'package:produtos/presentantion/widgets/cor_seletor.dart';
import 'package:produtos/use_cases.dart';

class _Repo implements ICoresRepository {
  final buscas = <String?>[];

  @override
  Future<List<Cor>> obterCores({String? nome, bool? inativo}) async {
    buscas.add(nome);
    if (nome == null) {
      return [CorDto(id: 1, inativo: false, nome: 'AZUL'), CorDto(id: 2, inativo: false, nome: 'ROSA')];
    }
    return [CorDto(id: 1, inativo: false, nome: 'AZUL')];
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  late _Repo repo;

  setUp(() async {
    await sl.reset();
    repo = _Repo();
    sl.registerFactory<CoresBloc>(
      () => CoresBloc(
        RecuperarCores(coresRepository: repo),
        DesativarCor(coresRepository: repo),
      ),
    );
  });
  tearDown(() async => sl.reset());

  testWidgets('busca no servidor 300 ms depois da última letra, sem perder o campo',
      (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: SivTheme.tema,
        home: const Scaffold(body: CorSeletor()),
      ),
    );
    await t.pumpAndSettle();
    expect(repo.buscas, [null]); // carga inicial

    final campo = find.byType(TextField);
    await t.enterText(campo, 'a');
    await t.pump(const Duration(milliseconds: 100));
    await t.enterText(campo, 'az');
    await t.pump(const Duration(milliseconds: 299));
    expect(repo.buscas, [null], reason: 'ainda dentro dos 300 ms');

    await t.pump(const Duration(milliseconds: 2));
    await t.pumpAndSettle();
    expect(repo.buscas, [null, 'az'], reason: 'uma só busca, com o texto final');
    expect(campo, findsOneWidget, reason: 'campo continua na tela');
    expect(find.text('az'), findsOneWidget);
  });

  testWidgets('modo compacto (modal): busca ao digitar, sem fechar o teclado',
      (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: SivTheme.tema,
        home: const Scaffold(body: CorSeletor(compacto: true)),
      ),
    );
    await t.pumpAndSettle();
    expect(repo.buscas, [null]);

    // abre a folha tocando no campo fechado
    await t.tap(find.byType(InkWell).first);
    await t.pumpAndSettle();

    final campo = find.byType(TextField);
    expect(campo, findsOneWidget);
    await t.enterText(campo, 'az');
    await t.pump(const Duration(milliseconds: 301));
    await t.pumpAndSettle();

    expect(repo.buscas, [null, 'az']);
    expect(find.byType(TextField), findsOneWidget);
    // resultado da busca aparece SEM fechar o teclado/sair do campo
    expect(find.text('ROSA'), findsNothing);
    expect(find.text('AZUL'), findsWidgets);
  });
}
