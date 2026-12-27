import 'dart:async';

import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/presentation/pages/pedido_entrada/componentes_entrada.dart';
import 'package:comercial/presentation/pages/pedido_entrada/painel_contagem_grade.dart';
import 'package:core/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/variacoes_fakes.dart';

VariacoesGatewayFake _gateway() => VariacoesGatewayFake(
      coresLista: const [
        VariacaoOpcao(id: 1, nome: 'Vinho'),
        VariacaoOpcao(id: 2, nome: 'Nude'),
        VariacaoOpcao(id: 3, nome: 'Azul'),
      ],
      estampasLista: const [
        VariacaoOpcao(id: 7, nome: 'Floral'),
        VariacaoOpcao(id: 8, nome: 'Listrada'),
      ],
      tamanhosLista: const [
        TamanhoOpcao(id: 1, nome: '34'),
        TamanhoOpcao(id: 2, nome: '36'),
        TamanhoOpcao(id: 3, nome: '38'),
        TamanhoOpcao(id: 4, nome: '40'),
        TamanhoOpcao(id: 5, nome: 'P'),
        TamanhoOpcao(id: 6, nome: 'M'),
        TamanhoOpcao(id: 7, nome: 'G'),
      ],
    );

Widget _painel(VariacoesProdutoBloc bloc) => comVariacoes(
      bloc,
      MaterialApp(
        theme: SivTheme.tema,
        home: Scaffold(
          body: PainelContagemGrade(
            titulo: 'Contar',
            subtitulo: 's',
            referenciaId: 1,
            referenciaNome: 'Aurora',
            corSeletor: (d) => const SizedBox(key: Key('cor_antigo')),
            tamanhoSeletor: (d) => const SizedBox(),
            estampaSeletor: (d) => const SizedBox(key: Key('estampa_antigo')),
            onSalvar: (l, i) {},
            onFechar: () {},
          ),
        ),
      ),
    );

Future<VariacoesGatewayFake> _mobile(WidgetTester t,
    {VariacoesGatewayFake? gateway, bool preCarga = true}) async {
  final g = gateway ?? _gateway();
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  nomesCor.clear();
  nomesTamanho.clear();
  final bloc = criarVariacoesBloc(g);
  addTearDown(bloc.close);
  if (preCarga) bloc.add(const VariacoesCarregadas());
  await t.pumpWidget(_painel(bloc));
  await t.pumpAndSettle();
  return g;
}

void main() {
  Future<void> abrirFolha(WidgetTester t, String linha) async {
    await t.tap(find.byKey(Key('resumo_${linha}_linha')));
    await t.pumpAndSettle();
  }

  Future<void> confirmar(WidgetTester t) async {
    await t.tap(find.textContaining('CONFIRMAR ·'));
    await t.pumpAndSettle();
  }

  testWidgets('mobile: cores e tamanhos saem das folhas de seleção', (t) async {
    await _mobile(t);
    expect(find.byKey(const Key('cor_antigo')), findsNothing);
    expect(find.byKey(const Key('estampa_antigo')), findsNothing);

    await abrirFolha(t, 'cores');
    await t.tap(find.byKey(const Key('cor_sel_1')));
    await t.tap(find.byKey(const Key('cor_sel_2')));
    await confirmar(t);
    expect(find.text('CORES · 2 selecionadas'), findsOneWidget);

    await abrirFolha(t, 'tamanhos');
    await t.tap(find.byKey(const Key('tam_sel_1')));
    await t.tap(find.byKey(const Key('tam_sel_5')));
    await confirmar(t);
    expect(find.text('TAMANHOS · 2 selecionados'), findsOneWidget);
  });

  testWidgets('estampa: seleção única escolhe e fecha', (t) async {
    await _mobile(t);
    await abrirFolha(t, 'estampa');
    await t.tap(find.byKey(const Key('estampa_7')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('estampa_7')), findsNothing); // folha fechou
    expect(find.text('ESTAMPA · 1 selecionada'), findsOneWidget);
  });

  testWidgets('marcar todos numéricos marca só o grupo', (t) async {
    await _mobile(t);
    await abrirFolha(t, 'tamanhos');
    await t.tap(find.byKey(const Key('tam_marcar_todos_letras')));
    await t.pump();
    expect(find.textContaining('CONFIRMAR ·'), findsOneWidget);
    expect(find.text('CONFIRMAR · 0'), findsNothing);
  });

  testWidgets('tocar em cores abre na hora, mesmo com a rede atrasada', (t) async {
    final g = _gateway()..atraso = Completer<void>();
    await _mobile(t, gateway: g);

    await t.tap(find.byKey(const Key('resumo_cores_linha')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));

    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(find.byKey(const Key('cor_sel_1')), findsNothing);

    g.atraso!.complete();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cor_sel_1')), findsOneWidget);
  });

  testWidgets('falha na carga: TENTAR DE NOVO recarrega e mostra a lista', (t) async {
    final g = _gateway()..falha = true;
    await _mobile(t, gateway: g);

    await abrirFolha(t, 'cores');
    expect(find.text('TENTAR DE NOVO'), findsOneWidget);

    g.falha = false;
    await t.tap(find.byKey(const Key('sel_tentar_novamente')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cor_sel_1')), findsOneWidget);
  });

  testWidgets('cadastrar cor nova chega pelo estado e já fica marcada', (t) async {
    await _mobile(t);
    await abrirFolha(t, 'cores');

    await t.enterText(find.byType(TextField).last, 'Rosa');
    await t.pump();
    await t.tap(find.byKey(const Key('sel_cadastrar')));
    await t.pumpAndSettle();
    expect(find.text('CONFIRMAR · 1'), findsOneWidget);
    await confirmar(t);

    expect(find.text('CORES · 1 selecionadas'), findsOneWidget);
  });
}
