import 'package:core/bloc_test.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';
import 'package:entregas/presentation.dart';
import 'package:entregas/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

const _t = TabelaFreteMotoboy(id: 1, nome: 'T', ativo: true, adicionalRetorno: 5);

class _Listar extends Fake implements ListarTabelasFreteMotoboy {
  @override
  Future<List<TabelaFreteMotoboy>> call() async => [_t];
}

class _Obter extends Fake implements ObterTabelaFreteMotoboy {
  @override
  Future<TabelaFreteMotoboy> call(int id) async => _t;
}

class _Salvar extends Fake implements SalvarTabelaFreteMotoboy {
  String? nome;
  @override
  Future<void> call({
    int? id,
    required String nome,
    required bool ativo,
    required double adicionalRetorno,
  }) async =>
      this.nome = nome;
}

class _Canais extends Fake implements ListarCanaisFreteMotoboy {
  @override
  Future<List<CanalFreteMotoboy>> call() async =>
      [const CanalFreteMotoboy(canal: 'balcao', tabelaId: 1)];
}

class _Vincular extends Fake implements VincularCanalFreteMotoboy {
  String? canal;
  int? tabela;
  @override
  Future<void> call(String canal, int? tabelaId) async {
    this.canal = canal;
    tabela = tabelaId;
  }
}

class _Falha extends Fake implements ExcluirTabelaFreteMotoboy {
  @override
  Future<void> call(int id) async => throw Exception('x');
}

class _SalvarLinha extends Fake implements SalvarLinhaFreteMotoboy {}

class _ExcluirLinha extends Fake implements ExcluirLinhaFreteMotoboy {}

void main() {
  final salvar = _Salvar();
  final vincular = _Vincular();

  FreteMotoboyBloc bloc() => FreteMotoboyBloc(
        _Listar(),
        _Obter(),
        salvar,
        _Falha(),
        _SalvarLinha(),
        _ExcluirLinha(),
        _Canais(),
        vincular,
      );

  blocTest<FreteMotoboyBloc, FreteMotoboyState>(
    'iniciar carrega tabelas e canais',
    build: bloc,
    act: (b) => b.add(FreteMotoboyIniciou()),
    verify: (b) {
      expect(b.state.step, FreteMotoboyStep.sucesso);
      expect(b.state.tabelas, [_t]);
      expect(b.state.tabelaDoCanal('balcao'), 1);
      expect(b.state.tabelaDoCanal('pedido'), isNull);
    },
  );

  blocTest<FreteMotoboyBloc, FreteMotoboyState>(
    'vincular canal chama use case e recarrega',
    build: bloc,
    act: (b) => b.add(FreteMotoboyCanalVinculado('pedido', 1)),
    verify: (b) {
      expect(vincular.canal, 'pedido');
      expect(vincular.tabela, 1);
      expect(b.state.step, FreteMotoboyStep.sucesso);
    },
  );

  blocTest<FreteMotoboyBloc, FreteMotoboyState>(
    'salvar tabela envia nome',
    build: bloc,
    act: (b) => b.add(FreteMotoboyTabelaSalva(
        nome: 'Nova', ativo: true, adicionalRetorno: 2)),
    verify: (_) => expect(salvar.nome, 'Nova'),
  );

  blocTest<FreteMotoboyBloc, FreteMotoboyState>(
    'falha na ação vai para step falha',
    build: bloc,
    act: (b) => b.add(FreteMotoboyTabelaExcluida(1)),
    errors: () => [isA<Exception>()],
    verify: (b) => expect(b.state.step, FreteMotoboyStep.falha),
  );
}
