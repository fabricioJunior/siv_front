import 'package:comercial/domain/data/repositories/i_ecommerce_links_repository.dart';
import 'package:comercial/domain/models/ecommerce_link.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements IEcommerceLinksRepository {
  final salvos = <List<EcommerceLink>>[];
  bool falhar = false;

  @override
  Future<List<EcommerceLink>> recuperar(int ecommerceId) async => const [
        EcommerceLink(titulo: 'A', url: '/loja'),
        EcommerceLink(titulo: 'B', url: 'https://b.com', icone: 'instagram'),
      ];

  @override
  Future<void> salvar(int ecommerceId, List<EcommerceLink> links) async =>
      falhar ? throw Exception('x') : salvos.add(links);
}

void main() {
  late _Repo repo;
  late EcommerceLinksCubit cubit;

  setUp(() async {
    repo = _Repo();
    cubit = EcommerceLinksCubit(
      RecuperarLinksEcommerce(repository: repo),
      SalvarLinksEcommerce(repository: repo),
    );
    await cubit.carregar(1);
  });

  tearDown(() => cubit.close());

  test('carrega sem alteração pendente', () {
    expect(cubit.state.step, EcommerceLinksStep.pronto);
    expect(cubit.state.links.map((l) => l.titulo), ['A', 'B']);
    expect(cubit.state.temAlteracao, isFalse);
  });

  test('mover segue a convenção do ReorderableListView', () {
    cubit.mover(0, 2); // A vai para o fim
    expect(cubit.state.links.map((l) => l.titulo), ['B', 'A']);
    expect(cubit.state.temAlteracao, isTrue);
  });

  test('adicionar, editar, ocultar e remover', () {
    cubit.salvarLink(const EcommerceLink(titulo: 'C', url: 'tel:1'));
    cubit.salvarLink(const EcommerceLink(titulo: 'A2', url: '/x'), indice: 0);
    cubit.alternarAtivo(1);
    expect(cubit.state.links.map((l) => (l.titulo, l.ativo)),
        [('A2', true), ('B', false), ('C', true)]);
    cubit.remover(2);
    expect(cubit.state.links.length, 2);
  });

  test('publicar envia o rascunho na ordem e zera a pendência', () async {
    cubit.mover(1, 0);
    await cubit.publicar();
    expect(repo.salvos.single.map((l) => l.titulo), ['B', 'A']);
    expect(cubit.state.temAlteracao, isFalse);
    expect(cubit.state.publicadoEm, isNotNull);
  });

  test('falha ao publicar mantém o rascunho e informa o erro', () async {
    repo.falhar = true;
    cubit.remover(0);
    await cubit.publicar();
    expect(cubit.state.temAlteracao, isTrue);
    expect(cubit.state.erro, isNotEmpty);
    expect(cubit.state.publicando, isFalse);
  });

  test('descartar volta ao publicado', () {
    cubit.remover(0);
    cubit.descartar();
    expect(cubit.state.temAlteracao, isFalse);
  });

  test('validação de url igual à do backend', () {
    for (final ok in ['https://a.com', 'mailto:a@b.c', 'tel:+5586', '/loja']) {
      expect(EcommerceLink.urlValida(ok), isTrue, reason: ok);
    }
    for (final ruim in ['a.com', 'javascript:alert(1)', '', 'https://']) {
      expect(EcommerceLink.urlValida(ruim), isFalse, reason: ruim);
    }
  });
}
