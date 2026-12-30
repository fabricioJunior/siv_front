import 'dart:async';

import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

class _Pedido implements Pedido {
  _Pedido(this.origem);

  @override
  final String origem;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Recuperar implements RecuperarPedidos {
  final pendentes = <List<String>?, Completer<List<Pedido>>>{};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final origens = invocation.namedArguments[#origens] as List<String>?;
    return (pendentes[origens] = Completer<List<Pedido>>()).future;
  }
}

class _Contar implements ContarPedidosPorSituacao {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(); // contagem falha em silêncio no bloc
}

class _Cancelar implements CancelarPedido {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Itens implements ListarItensPedido {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('resposta atrasada sem filtro não sobrescreve a do e-commerce', () async {
    final recuperar = _Recuperar();
    final bloc = PedidosBloc(recuperar, _Cancelar(), _Itens(), _Contar());

    bloc
      ..add(PedidosIniciou())
      ..add(PedidosFiltroOrigemEcommerceAlterado(true));
    await pumpEventQueue();

    MapEntry<List<String>?, Completer<List<Pedido>>> pedido(bool filtrado) =>
        recuperar.pendentes.entries
            .firstWhere((e) => (e.key != null) == filtrado);

    pedido(true).value.complete([_Pedido('ecommerce')]);
    await pumpEventQueue();
    pedido(false).value.complete([_Pedido('atendente_humano')]);
    await pumpEventQueue();

    expect(bloc.state.pedidos.map((p) => p.origem), ['ecommerce']);
    await bloc.close();
  });
}
