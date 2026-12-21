import 'package:comercial/domain/data/repositories/i_ecommerce_banners_repository.dart';
import 'package:comercial/domain/data/repositories/i_ecommerce_repository.dart';
import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/presentation/pages/ecommerce_configuracao_formulario.dart';
import 'package:comercial/use_cases.dart';
import 'package:core/injecoes.dart';
import 'package:core/permissoes/i_permissoes_controller.dart';
import 'package:core/seletores.dart';
import 'package:core/tema.dart';
import 'package:empresas/domain/data/repositories/i_empresas_repository.dart';
import 'package:empresas/domain/data/repositories/i_terminais_repository.dart';
import 'package:empresas/domain/entities/empresa.dart';
import 'package:empresas/domain/entities/terminal.dart';
import 'package:empresas/presentation.dart';
import 'package:empresas/use_cases.dart';
import 'package:financeiro/domain/data/repositories/i_formas_de_pagamento_repository.dart';
import 'package:financeiro/domain/models/forma_de_pagamento.dart';
import 'package:financeiro/presentation.dart';
import 'package:financeiro/use_cases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:precos/models.dart';
import 'package:precos/presentation.dart';
import 'package:precos/repositorios.dart';
import 'package:precos/use_cases.dart';

class _EcommerceRepositorioFake implements IEcommerceRepository {
  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _PermissoesControllerFake implements IPermissoesController {
  @override
  Future<bool> acessoPermitido({String? idComponente, int? grupoId}) async => true;

  @override
  bool temAcesso({String? idComponente, int? grupoId}) => true;
}

class _EcommerceRepositorioComDadosFake implements IEcommerceRepository {
  @override
  Future<Ecommerce> recuperarEcommerce(int id) async => Ecommerce.create(
        id: id,
        empresaId: 1,
        titulo: 'Loja teste',
      );

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _EcommerceBannersRepositorioFake implements IEcommerceBannersRepository {
  @override
  Future<List<EcommerceBanner>> recuperarBanners(int ecommerceId) async => const [];

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _EmpresasRepositorioFake implements IEmpresasRepository {
  @override
  Future<List<Empresa>> getEmpresas() async => const [];

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _TerminaisRepositorioFake implements ITerminaisRepository {
  @override
  Future<List<Terminal>> recuperarTerminais({
    required int empresaId,
    String? nome,
    bool? inativo,
  }) async =>
      [];

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FormasDePagamentoRepositorioFake implements IFormasDePagamentoRepository {
  @override
  Future<List<FormaDePagamento>> recuperarFormasDePagamento({String? filtro}) async =>
      const [];

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _TabelasDePrecoRepositorioFake implements ITabelasDePrecoRepository {
  @override
  Future<List<TabelaDePreco>> obterTabelasDePreco({String? nome, bool? inativa}) async => [
        TabelaDePreco.create(id: 1, nome: 'Padrão', padrao: true, inativa: false),
      ];

  @override
  noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  setUp(() {
    sl.reset();

    final ecommerceRepo = _EcommerceRepositorioFake();
    sl.registerFactory<EcommerceConfiguracaoBloc>(
      () => EcommerceConfiguracaoBloc(
        RecuperarEcommerce(repository: ecommerceRepo),
        SalvarEcommerce(repository: ecommerceRepo),
      ),
    );

    final empresasRepo = _EmpresasRepositorioFake();
    sl.registerFactory<EmpresasBloc>(
      () => EmpresasBloc(RecuperarEmpresas(empresasRepository: empresasRepo)),
    );

    final terminaisRepo = _TerminaisRepositorioFake();
    sl.registerFactory<TerminaisBloc>(
      () => TerminaisBloc(
        RecuperarTerminais(repository: terminaisRepo),
        DesativarTerminal(repository: terminaisRepo),
      ),
    );

    final formasRepo = _FormasDePagamentoRepositorioFake();
    sl.registerFactory<FormasDePagamentoBloc>(
      () => FormasDePagamentoBloc(RecuperarFormasDePagamento(repository: formasRepo)),
    );

    final tabelasRepo = _TabelasDePrecoRepositorioFake();
    sl.registerFactory<TabelasDePrecoBloc>(
      () => TabelasDePrecoBloc(
        RecuperarTabelasDePreco(tabelasDePrecoRepository: tabelasRepo),
        DesativarTabelaDePreco(tabelasDePrecoRepository: tabelasRepo),
      ),
    );
  });

  testWidgets(
    'formulário de novo e-commerce renderiza SeletorGenerico dentro do SivCard sem erro',
    (tester) async {
      // Tela de celular -- reproduz o mesmo contexto dos outros bugs de
      // Material ausente e overflow nesta família de telas.
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: SivTheme.tema,
          home: Scaffold(
            body: EcommerceConfiguracaoFormulario(
              empresaId: 1,
              tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
                modo: TabelasDePrecoSeletorModo.unica,
                itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                onChanged: data.onChanged,
                onlyView: data.onlyView,
                titulo: 'Tabela de preço',
              ),
              empresaSeletor: (data) => EmpresaSeletor(
                titulo: 'Empresa de estoque',
                itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                onChanged: data.onChanged,
                onlyView: data.onlyView,
              ),
              terminalSeletor: ({
                required empresaId,
                tipoFiltro,
                required data,
              }) =>
                  TerminalSeletor(
                empresaId: empresaId,
                tipoFiltro: tipoFiltro,
                itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                onChanged: data.onChanged,
                onlyView: data.onlyView,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // "Tabela de preço" vive na aba "Configurações" -- formulário virou
      // 3 abas (Design/Integração/Configurações), ver
      // ecommerce_configuracao_formulario.dart.
      await tester.ensureVisible(find.text('Configurações'));
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      expect(find.text('Tabela de preço'), findsOneWidget);
    },
  );

  test('validação da tolerância do frete', () {
    expect(validarToleranciaFrete('-1'), isNotNull);
    expect(validarToleranciaFrete('100,01'), isNotNull);
    expect(validarToleranciaFrete('abc'), isNotNull);
    expect(validarToleranciaFrete(''), isNull);
    expect(interpretarToleranciaFrete(' '), 1.0);
    expect(validarToleranciaFrete('0'), isNull);
    expect(validarToleranciaFrete('2,50'), isNull);
    expect(validarToleranciaFrete('100'), isNull);
    expect(interpretarToleranciaFrete('2,5'), 2.5);
  });

  testWidgets(
    'formulário de e-commerce existente mostra o botão para produtos no site',
    (tester) async {
      sl.unregister<EcommerceConfiguracaoBloc>();
      sl.registerLazySingleton<IPermissoesController>(_PermissoesControllerFake.new);
      final ecommerceRepo = _EcommerceRepositorioComDadosFake();
      sl.registerFactory<EcommerceConfiguracaoBloc>(
        () => EcommerceConfiguracaoBloc(
          RecuperarEcommerce(repository: ecommerceRepo),
          SalvarEcommerce(repository: ecommerceRepo),
        ),
      );
      final bannersRepo = _EcommerceBannersRepositorioFake();
      sl.registerFactory<EcommerceBannersBloc>(
        () => EcommerceBannersBloc(
          RecuperarBannersEcommerce(repository: bannersRepo),
          CriarBannerEcommerce(repository: bannersRepo),
          AtualizarBannerEcommerce(repository: bannersRepo),
          ExcluirBannerEcommerce(repository: bannersRepo),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: SivTheme.tema,
          home: Scaffold(
            body: SizedBox(
              width: 386,
              child: EcommerceConfiguracaoFormulario(
                empresaId: 1,
                ecommerceId: 7,
                tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
                  modo: TabelasDePrecoSeletorModo.unica,
                  itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                  onChanged: data.onChanged,
                  onlyView: data.onlyView,
                  titulo: 'Tabela de preço',
                ),
                empresaSeletor: (data) => EmpresaSeletor(
                  titulo: 'Empresa de estoque',
                  itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                  onChanged: data.onChanged,
                  onlyView: data.onlyView,
                ),
                terminalSeletor: ({
                  required empresaId,
                  tipoFiltro,
                  required data,
                }) =>
                    TerminalSeletor(
                  empresaId: empresaId,
                  tipoFiltro: tipoFiltro,
                  itemsSelecionadosInicial: data.itemsSelecionadosInicial,
                  onChanged: data.onChanged,
                  onlyView: data.onlyView,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // "Produtos no site" (atalho) vive na aba "Configurações" -- o rótulo
      // é montado como "$label · $valor" num único Text.rich, então
      // find.text() (igualdade exata) nunca bateria; textContaining é o
      // certo aqui (bug pré-existente da asserção, só ficou visível agora
      // que a aba deixou de ser exibida junto de tudo o resto).
      await tester.ensureVisible(find.text('Configurações'));
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Produtos no site'), findsOneWidget);
    },
  );
}
