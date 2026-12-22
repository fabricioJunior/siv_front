import 'package:core/bloc_test.dart';
import 'package:entregas/domain/models/frete.dart';
import 'package:entregas/presentation.dart';
import 'package:entregas/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRecuperar extends Fake implements RecuperarConfiguracaoFrete {
  @override
  Future<ConfiguracaoFrete> call() => throw UnimplementedError();
}

class _FakeListar extends Fake implements ListarTransportadorasFrete {}

class _FakeSalvar extends Fake implements SalvarTransportadorasFrete {
  List<int>? enviado;
  List<int>? enviadoServicos;

  @override
  Future<void> call({
    required bool ativo,
    required List<int> transportadoras,
    required List<int> servicos,
  }) async {
    enviado = transportadoras;
    enviadoServicos = servicos;
  }
}

class _FakeAgencias extends Fake implements ListarAgenciasFrete {}

class _FakeIntegracao extends Fake implements SalvarIntegracaoFrete {
  static String? secret = 'x';
  static String? clientId;

  @override
  Future<void> call({
    required bool ativo,
    required bool sandbox,
    required String clientId,
    String? clientSecret,
  }) async {
    secret = clientSecret;
    _FakeIntegracao.clientId = clientId;
  }
}

class _FakeUrl extends Fake implements ObterUrlAutorizacaoFrete {
  @override
  Future<String> call() async => 'https://me/auth';
}

void main() {
  final salvar = _FakeSalvar();

  blocTest<ConfiguracaoFreteBloc, ConfiguracaoFreteState>(
    'salvar envia a lista marcada',
    build: () => ConfiguracaoFreteBloc(_FakeRecuperar(), _FakeListar(), salvar,
        _FakeAgencias(), _FakeIntegracao(), _FakeUrl()),
    act: (bloc) => bloc.add(ConfiguracaoFreteSalvar([1, 2], [5])),
    expect: () => [
      isA<ConfiguracaoFreteState>()
          .having((s) => s.step, 'step', ConfiguracaoFreteStep.salvando),
      isA<ConfiguracaoFreteState>()
          .having((s) => s.step, 'step', ConfiguracaoFreteStep.salvo),
    ],
    verify: (_) {
      expect(salvar.enviado, [1, 2]);
      expect(salvar.enviadoServicos, [5]);
    },
  );

  blocTest<ConfiguracaoFreteBloc, ConfiguracaoFreteState>(
    'salvar integração envia secret nulo quando vazio',
    build: () => ConfiguracaoFreteBloc(
        _FakeRecuperar(), _FakeListar(), salvar, _FakeAgencias(), _FakeIntegracao(), _FakeUrl()),
    act: (bloc) => bloc.add(ConfiguracaoFreteSalvarIntegracao(
        ativo: true, sandbox: true, clientId: ' abc ', clientSecret: ' ')),
    verify: (_) {
      expect(_FakeIntegracao.secret, isNull);
      expect(_FakeIntegracao.clientId, 'abc');
    },
    errors: () => [isA<UnimplementedError>()],
  );

  blocTest<ConfiguracaoFreteBloc, ConfiguracaoFreteState>(
    'autorizar obtém url',
    build: () => ConfiguracaoFreteBloc(
        _FakeRecuperar(), _FakeListar(), salvar, _FakeAgencias(), _FakeIntegracao(), _FakeUrl()),
    act: (bloc) => bloc.add(ConfiguracaoFreteAutorizar()),
    expect: () => [
      isA<ConfiguracaoFreteState>()
          .having((s) => s.step, 'step', ConfiguracaoFreteStep.autorizando),
      isA<ConfiguracaoFreteState>()
          .having((s) => s.step, 'step', ConfiguracaoFreteStep.urlPronta)
          .having((s) => s.urlAutorizacao, 'url', 'https://me/auth'),
    ],
  );

  test('configs antigas com nome casam com a transportadora por nome', () {
    const lista = [
      TransportadoraFrete(id: 1, nome: 'Correios'),
      TransportadoraFrete(id: 2, nome: 'Jadlog'),
    ];
    expect(idsTransportadorasSalvas(['correios', 2], lista), {1, 2});
    expect(idsTransportadorasSalvas(['Azul'], lista), isEmpty);
  });
}
