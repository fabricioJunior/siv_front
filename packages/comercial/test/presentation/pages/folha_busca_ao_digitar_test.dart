import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/presentation/pages/pedido_entrada/folha_seletores_contagem.dart';
import 'package:core/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/variacoes_fakes.dart';

Future<void> _abrir(
  WidgetTester t,
  Future<Object?> Function(BuildContext, VariacoesProdutoBloc) abrir,
) async {
  final bloc = criarVariacoesBloc(VariacoesGatewayFake(
    coresLista: [
      VariacaoOpcao(id: 1, nome: 'ABACATE'),
      VariacaoOpcao(id: 2, nome: 'AMARELO'),
    ],
    estampasLista: [
      VariacaoOpcao(id: 1, nome: 'FLORAL'),
      VariacaoOpcao(id: 2, nome: 'LISTRADA'),
    ],
  ))
    ..add(const VariacoesCarregadas());
  await t.pumpWidget(MaterialApp(
    theme: SivTheme.tema,
    home: Builder(
      builder: (ctx) =>
          TextButton(onPressed: () => abrir(ctx, bloc), child: const Text('abrir')),
    ),
  ));
  await t.tap(find.text('abrir'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('folha de cores filtra a cada letra, sem fechar o teclado',
      (t) async {
    await _abrir(
      t,
      (ctx, bloc) =>
          abrirFolhaCores(context: ctx, bloc: bloc, selecionados: const {}),
    );
    expect(find.text('ABACATE'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'amar');
    await t.pump(); // um frame só, como ao digitar

    expect(find.text('ABACATE'), findsNothing);
    expect(find.text('AMARELO'), findsOneWidget);
  });

  testWidgets('folha de estampas filtra a cada letra, sem fechar o teclado',
      (t) async {
    await _abrir(
      t,
      (ctx, bloc) =>
          abrirFolhaEstampa(context: ctx, bloc: bloc, selecionados: const {}),
    );
    expect(find.text('FLORAL'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'list');
    await t.pump();

    expect(find.text('FLORAL'), findsNothing);
    expect(find.text('LISTRADA'), findsOneWidget);
  });
}
