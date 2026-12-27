import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/presentation/pages/pedido_entrada/componentes_entrada.dart';
import 'package:comercial/presentation/pages/pedido_entrada/painel_contagem_grade.dart';
import 'package:core/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/variacoes_fakes.dart';

void main() {
  setUp(() {
    nomesCor.clear();
    nomesTamanho.clear();
  });

  test('compararTamanhos: números pelo valor, depois letras na ordem usual, depois o resto', () {
    final nomes = ['XG', '44', 'M', '34', 'GG', 'P', '10', '38', 'PP', 'G', '40,5', 'UN', 'Zeta', 'G1'];
    nomes.sort(compararTamanhos);
    expect(nomes, ['10', '34', '38', '40,5', '44', 'PP', 'P', 'M', 'G', 'GG', 'XG', 'G1', 'UN', 'Zeta']);
  });

  testWidgets('colunas de tamanho saem em ordem: 34 vem antes do 36 mesmo cadastrado depois',
      (t) async {
    t.view.physicalSize = const Size(1200, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final bloc = criarVariacoesBloc(VariacoesGatewayFake(
      coresLista: const [VariacaoOpcao(id: 1, nome: 'Vinho')],
      tamanhosLista: const [
        TamanhoOpcao(id: 4, nome: '36'),
        TamanhoOpcao(id: 5, nome: '38'),
        TamanhoOpcao(id: 6, nome: '40'),
        TamanhoOpcao(id: 11, nome: '34'),
      ],
    ))
      ..add(const VariacoesCarregadas());
    addTearDown(bloc.close);
    await t.pumpWidget(comVariacoes(
      bloc,
      MaterialApp(
        theme: SivTheme.tema,
        home: Scaffold(
          body: PainelContagemGrade(
            titulo: 'Contar',
            subtitulo: 's',
            referenciaId: 1,
            referenciaNome: 'Aurora',
            corSeletor: (d) => const SizedBox(),
            tamanhoSeletor: (d) => const SizedBox(),
            onSalvar: (l, i) {},
            onFechar: () {},
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();

    Future<void> naFolha(String linha, Key item) async {
      await t.tap(find.byKey(Key('resumo_${linha}_linha')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(item));
      await t.pump();
      await t.tap(find.textContaining('CONFIRMAR ·'));
      await t.pumpAndSettle();
    }

    await naFolha('cores', const Key('cor_sel_1'));
    await naFolha('tamanhos', const Key('tam_marcar_todos_numericos'));

    final xs = ['34', '36', '38', '40'].map((n) => t.getTopLeft(find.text(n).last).dx).toList();
    expect(xs, orderedEquals([...xs]..sort()));
  });
}
