import 'package:comercial/domain/data/remote/i_pedido_entrada_remote_data_source.dart';
import 'package:comercial/domain/models/pedido_entrada.dart';
import 'package:comercial/domain/use_cases/pedido_entrada/pedido_entrada_use_cases.dart';
import 'package:comercial/presentation/blocs/pedido_entrada_bloc/pedido_entrada_bloc.dart';
import 'package:comercial/presentation/pages/pedido_entrada_page.dart';
import 'package:comercial/domain/use_cases/conferir_pedido.dart';
import 'package:comercial/domain/use_cases/faturar_pedido.dart';
import 'package:core/injecoes.dart';
import 'package:core/permissoes/i_permissoes_controller.dart';
import 'package:core/sessao.dart';
import 'package:core/seletores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/leituras_copia_fake.dart';

Map<String, dynamic> _json({bool contado = false}) => {
      'pedidoId': 9,
      'origemEntrada': 'NFE',
      'nfe': {
        'chaveAcesso': '3526' * 11,
        'numero': '123',
        'serie': '1',
        'emitenteNome': 'Fornecedor Ltda',
        'emitenteDocumento': '12345678000199',
        'valorTotal': '100.00',
      },
      'linhas': [
        {
          'id': 1,
          'sequencia': 1,
          'codigoFornecedor': 'A1',
          'descricao': 'Calça Wide Leg',
          'quantidadeNfe': '10',
          'valorUnitario': '10',
          'valorTotal': '100',
          'status': 'mapeado',
          'produtoId': 11,
          'quantidadeContada': contado ? 9 : null,
          'diferenca': contado ? -1 : null,
          'divergente': contado,
        },
        {
          'id': 2,
          'sequencia': 2,
          'descricao': 'Vestido Luna',
          'quantidadeNfe': '24',
          'valorUnitario': '60',
          'valorTotal': '1440',
          'status': 'nao_cadastrado',
        },
      ],
      'contagens': [],
      'totais': {'nfe': 34, 'contado': contado ? 9 : 0},
      'pendencias': [
        'Item 1 (Calça Wide Leg): falta a contagem',
        'Item 2 (Vestido Luna): ainda sem produto',
      ],
    };

Map<String, dynamic> _jsonContagem({
  bool comContagem = false,
  bool comLivre = false,
  Map<String, dynamic> extra = const {},
}) =>
    {
      'pedidoId': 9,
      'origemEntrada': 'CONTAGEM',
      'nfe': null,
      'linhas': [],
      'contagens': comContagem
          ? [
              {
                'produtoId': 5,
                'quantidade': '3',
                'referenciaId': 77,
                'referenciaNome': 'Vestido Luna',
                'corId': 1,
                'corNome': 'Preto',
                'tamanhoId': 2,
                'tamanhoNome': 'M',
              },
            ]
          : [],
      'contagensLivres': comLivre
          ? [
              {
                'id': 1,
                'descricao': 'Vestido Luna',
                'corId': 1,
                'tamanhoId': 2,
                'quantidade': '3',
              },
            ]
          : [],
      'totais': {'nfe': 0, 'contado': comContagem ? 3 : 0},
      'pendencias': [],
      ...extra,
    };

class _Sessao implements IAcessoGlobalSessao {
  @override
  int? get caixaIdDaSessao => 1;
  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.memberName == #dadosSincronizados) return true;
    if (i.memberName == #sincronizandoDados) return const Stream<bool>.empty();
    return null;
  }
}

class _Conferir implements ConferirPedido {
  @override
  Future<void> call(int id, {bool processarComDivergencia = false}) async {}
}

class _Faturar implements FaturarPedido {
  static int chamadas = 0;
  static bool falha = false;
  @override
  Future<void> call(int id, {required int caixaId}) async {
    chamadas++;
    if (falha) throw Exception('Servidor recusou');
  }
}

class _Remoto implements IPedidoEntradaRemoteDataSource {
  List<ItemContagem>? contagemEnviada;
  List<ItemContagem>? livreEnviada;
  final lotes = <Map<int, int>>[];
  final lotesIds = <String?>[];
  final motivos = <String?>[];
  List<int>? associados;
  int? associadoRef;
  int? associadoCategoria;
  bool semNfe = false;
  bool comLivre = false;
  Map<String, dynamic> extra = const {};

  @override
  Future<EntradaResumo> obter(int pedidoId) async => EntradaResumo.fromJson(
        semNfe ? _jsonContagem(comLivre: comLivre, extra: extra) : _json(),
      );

  @override
  Future<EntradaResumo> registrarContagem(
    int pedidoId,
    List<ItemContagem> itens, {
    String? origem,
    String? motivo,
  }) async {
    contagemEnviada = itens;
    return EntradaResumo.fromJson(
      semNfe
          ? _jsonContagem(comContagem: true, extra: extra)
          : _json(contado: true),
    );
  }

  @override
  Future<EntradaResumo> registrarContagemLivre(
    int pedidoId,
    List<ItemContagem> itens,
  ) async {
    livreEnviada = itens;
    return EntradaResumo.fromJson(_jsonContagem(comLivre: true));
  }

  @override
  Future<EntradaResumo> registrarLeituras(
    int pedidoId,
    Map<int, int> deltas, {
    String? loteId,
    String? motivo,
  }) async {
    lotes.add(Map.of(deltas));
    lotesIds.add(loteId);
    motivos.add(motivo);
    final lido = deltas.values.fold<int>(0, (a, b) => a + b);
    return EntradaResumo.fromJson(_jsonContagem(
      comContagem: true,
      extra: {
        ...extra,
        'conferencia': {
          'totalContado': 4,
          'totalLido': lido,
          'itens': [
            {'produtoId': 5, 'codigoDeBarras': 'A', 'descricao': 'Calcinha', 'contado': 4, 'lido': lido},
          ],
        },
      },
    ));
  }

  @override
  Future<EntradaResumo> associarContagemLivre(
    int pedidoId,
    List<int> ids, {
    int? referenciaId,
    int? categoriaId,
    String? nome,
  }) async {
    associados = ids;
    associadoRef = referenciaId;
    associadoCategoria = categoriaId;
    return EntradaResumo.fromJson(_jsonContagem(comContagem: true));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _Permissoes implements IPermissoesController {
  final Set<String> ok;
  _Permissoes(this.ok);
  @override
  Future<bool> acessoPermitido({String? idComponente, int? grupoId}) async =>
      ok.contains(idComponente);
  @override
  bool temAcesso({String? idComponente, int? grupoId}) =>
      ok.contains(idComponente);
}

void main() {
  late _Remoto remoto;
  Object? argsCadastro;
  int? retornoCadastro;
  var permissoes = {'PRDFM003', 'PRDFM008'};
  final rotas = <String>[];

  Future<void> abrir(WidgetTester tester, {Size tamanho = const Size(420, 1400)}) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await sl.reset();
    sl.registerSingleton<IAcessoGlobalSessao>(_Sessao());
    sl.registerSingleton<IPermissoesController>(_Permissoes(permissoes));
    sl.registerFactory<PedidoEntradaBloc>(
      () => PedidoEntradaBloc(
        ImportarNfeEntrada(remoto),
        CriarEntradaPorContagem(remoto),
        ObterPedidoEntrada(remoto),
        VincularLinhaEntrada(remoto),
        PreCadastrarLinhaEntrada(remoto),
        IgnorarLinhaEntrada(remoto),
        ResolverDivergenciaEntrada(remoto),
        RegistrarContagemEntrada(remoto),
        RegistrarContagemLivreEntrada(remoto),
        AssociarContagemLivreEntrada(remoto),
        DesassociarContagemLivreEntrada(remoto),
        CorrigirContagemEntrada(remoto),
        DecidirDivergenciaEntrada(remoto),
        RegistrarEtiquetasEntrada(remoto),
        FaturarEntrada(_Conferir(), _Faturar()),
        RegistrarLeiturasEntrada(remoto),
        _Sessao(),
        LeiturasCopiaFake(),
      ),
    );
    Widget falso(String n) => Text('seletor $n');
    SeletorWidget escolhe(String nome, int id) => (data) => TextButton(
          key: Key('escolher_$nome'),
          onPressed: () => data.onChanged?.call([
            SelectData(id: id, nome: nome, data: const {}),
          ]),
          child: Text('escolher $nome'),
        );
    await tester.pumpWidget(
      MaterialApp(
        // Faz as vezes do wizard de cadastro de referência (rota do app).
        onGenerateRoute: (settings) {
          if (const ['/entrada_contagem', '/entrada_contagem/nova', '/pedido']
              .contains(settings.name)) {
            rotas.add('${settings.name} ${settings.arguments ?? ''}'.trim());
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => Text('rota ${settings.name}'),
            );
          }
          if (settings.name != '/referencia_cadastro') return null;
          argsCadastro = settings.arguments;
          return MaterialPageRoute<int>(
            settings: settings,
            builder: (ctx) => Scaffold(
              body: TextButton(
                key: const Key('fecha_wizard'),
                onPressed: () => Navigator.of(ctx).pop(retornoCadastro),
                child: const Text('fecha'),
              ),
            ),
          );
        },
        home: PedidoEntradaPage(
          pedidoId: 9,
          categoriaSeletor: (_) => falso('categoria'),
          referenciaSeletor: (_) => falso('referencia'),
          referenciaContagemSeletor: escolhe('referencia', 77),
          corSeletor: escolhe('cor', 1),
          tamanhoSeletor: escolhe('tamanho', 2),
          buscarReferenciasParecidas: (nome) async => [
            const ReferenciaParecida(id: 41390, nome: 'Body Renda Floral'),
            const ReferenciaParecida(id: 77, nome: 'Vestido Luna'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // A referência da contagem vem da folha de busca (vale em qualquer largura).
  Future<void> escolherReferencia(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('resumo_referencia_linha')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('referencia_77')));
    await tester.pumpAndSettle();
  }

  setUp(() {
    remoto = _Remoto();
    argsCadastro = null;
    retornoCadastro = null;
    rotas.clear();
    _Faturar.chamadas = 0;
    _Faturar.falha = false;
    permissoes = {'PRDFM003', 'PRDFM008'};
  });
  tearDown(() async => sl.reset());

  testWidgets('NF-e: cartões de linha dentro do passo Contar', (tester) async {
    await abrir(tester);

    expect(find.text('Passo 1 de 5 · Contar'), findsOneWidget);
    expect(find.textContaining('NF-e 123/1 · Fornecedor Ltda'), findsOneWidget);
    expect(find.text('Pendências antes de conferir'), findsOneWidget);
    expect(find.text('1. Calça Wide Leg'), findsOneWidget);
    expect(find.text('Pré-cadastrar'), findsOneWidget);
    expect(find.text('Vincular a referência'), findsOneWidget);
    expect(find.byKey(const Key('entrada_contar_1')), findsOneWidget);
    expect(find.byKey(const Key('entrada_contar_2')), findsNothing);
  });

  testWidgets('NF-e: contar um SKU manda a contagem e mostra a diferença', (
    tester,
  ) async {
    await abrir(tester);

    await tester.tap(find.byKey(const Key('entrada_contar_1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('contagem_quantidade')), '9');
    await tester.pump();
    await tester.tap(find.text('SALVAR'));
    await tester.pumpAndSettle();

    expect(remoto.contagemEnviada!.single.produtoId, 11);
    expect(remoto.contagemEnviada!.single.linhaId, 1);
    expect(remoto.contagemEnviada!.single.quantidade, 9);
    expect(find.textContaining('Diferença: -1'), findsOneWidget);
    expect(find.text('Resolver divergência'), findsOneWidget);
  });

  testWidgets('mobile: contar referência × cor × tamanho na tela cheia', (
    tester,
  ) async {
    remoto.semNfe = true;
    await abrir(tester);

    expect(find.text('Nenhum produto contado ainda'), findsOneWidget);
    expect(find.byKey(const Key('trilha_segmentos')), findsOneWidget);

    await tester.tap(find.byKey(const Key('entrada_vazio_contar_ref')));
    await tester.pumpAndSettle();
    expect(find.text('COM REFERÊNCIA'), findsOneWidget);
    expect(find.text('SEM REFERÊNCIA'), findsOneWidget);
    // sem nada preenchido não há o que salvar
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'SALVAR')).onPressed,
      isNull,
    );

    await escolherReferencia(tester);
    await tester.tap(find.byKey(const Key('escolher_cor')));
    await tester.tap(find.byKey(const Key('escolher_tamanho')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('contagem_1_2')), '3');
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    await tester.tap(find.text('SALVAR'));
    await tester.pumpAndSettle();

    final item = remoto.contagemEnviada!.single;
    expect(item.linhaId, isNull);
    expect(item.referenciaId, 77);
    expect(item.corId, 1);
    expect(item.tamanhoId, 2);
    expect(item.quantidade, 3);
    expect(find.text('Vestido Luna'), findsOneWidget);
    expect(find.text('TERMINEI · ETIQUETAS'), findsOneWidget);
  });

  testWidgets('mobile: aba SEM REFERÊNCIA com sugestão "Contar nesta"', (
    tester,
  ) async {
    remoto.semNfe = true;
    await abrir(tester);
    await tester.tap(find.byKey(const Key('entrada_vazio_contar_ref')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('aba_sem_referencia')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('contagem_descricao')), 'Body rendado vinho');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Já existe? Referências parecidas'), findsOneWidget);
    expect(find.text('Body Renda Floral · REF 41390'), findsOneWidget);

    // sem cor/tamanho/quantidade o botão fica desabilitado
    expect(
      tester
          .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Salvar sem referência'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('escolher_cor')));
    await tester.tap(find.byKey(const Key('escolher_tamanho')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('contagem_1_2')), '5');
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    await tester.tap(find.text('Salvar sem referência'));
    await tester.pumpAndSettle();

    final item = remoto.livreEnviada!.single;
    expect(item.descricao, 'Body rendado vinho');
    expect(item.referenciaId, isNull);
    expect(item.corId, 1);
    expect(item.tamanhoId, 2);
  });

  testWidgets('mobile: barra −1/+1 fica acima do teclado; rodapé some e o total vai ao cabeçalho',
      (tester) async {
    remoto.semNfe = true;
    await abrir(tester);
    await tester.tap(find.byKey(const Key('entrada_vazio_contar_ref')));
    await tester.pumpAndSettle();
    await escolherReferencia(tester);
    await tester.tap(find.byKey(const Key('escolher_cor')));
    await tester.tap(find.byKey(const Key('escolher_tamanho')));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 400);
    await tester.tap(find.byKey(const Key('contagem_1_2')));
    await tester.pumpAndSettle();

    final barra = find.byKey(const Key('barra_teclado'));
    expect(barra, findsOneWidget);
    expect(tester.getBottomLeft(barra).dy, lessThanOrEqualTo(1400 - 400));
    expect(find.byKey(const Key('rodape_acao_entrada')), findsNothing);
    expect(find.byKey(const Key('painel_total_cabecalho')), findsOneWidget);
    // a faixa Editando vem logo acima da barra
    expect(tester.getBottomLeft(find.byKey(const Key('faixa_editando'))).dy,
        lessThanOrEqualTo(tester.getTopLeft(barra).dy + 0.5));

    await tester.tap(find.byKey(const Key('barra_mais')));
    await tester.tap(find.byKey(const Key('barra_mais')));
    await tester.tap(find.byKey(const Key('barra_menos')));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('contagem_1_2')))
          .controller!
          .text,
      '1',
    );
    Finder total(String t) => find.byWidgetPredicate((w) =>
        w is Text &&
        w.key == const Key('painel_total_cabecalho') &&
        w.data == t);
    expect(total('1 pç'), findsOneWidget);
    await tester.tap(find.byKey(const Key('barra_limpar')));
    await tester.pump();
    expect(total('0 pç'), findsOneWidget);
  });

  testWidgets('mobile: entrada vazia mostra os dois caminhos de contagem', (
    tester,
  ) async {
    remoto.semNfe = true;
    await abrir(tester, tamanho: const Size(390, 844));

    expect(find.byKey(const Key('entrada_estado_vazio')), findsOneWidget);
    expect(find.text('CONTAR COM REFERÊNCIA'), findsOneWidget);
    expect(find.text('CONTAR SEM REFERÊNCIA'), findsOneWidget);
    for (final k in ['entrada_vazio_contar_ref', 'entrada_vazio_contar_livre']) {
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44),
          reason: k);
    }

    // "sem referência" abre o painel já na aba sem referência
    await tester.tap(find.byKey(const Key('entrada_vazio_contar_livre')));
    await tester.pumpAndSettle();
    expect(find.text('Salvar sem referência'), findsOneWidget);
  });

  testWidgets('mobile: alvos de toque >= 44px e ação principal de 50-52px',
      (tester) async {
    remoto.semNfe = true;
    await abrir(tester);

    final seg = tester.getSize(find.byKey(const Key('trilha_segmentos')));
    expect(seg.height, greaterThanOrEqualTo(44));
    final fab = tester.getSize(find.byKey(const Key('entrada_vazio_contar_ref')));
    expect(fab.height, greaterThanOrEqualTo(44));
    final principal =
        tester.getSize(find.byKey(const Key('entrada_terminei_contar')));
    expect(principal.height, inInclusiveRange(50, 52));

    await tester.tap(find.byKey(const Key('entrada_vazio_contar_ref')));
    await tester.pumpAndSettle();
    for (final k in ['painel_fechar', 'aba_com_referencia', 'aba_sem_referencia']) {
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44),
          reason: k);
    }
    // cabeçalho do painel: 52px
    expect(tester.getSize(find.byKey(const Key('painel_fechar'))).width,
        greaterThanOrEqualTo(44));
  });

  testWidgets('contado nunca abaixo do lido: aviso e salvar desabilitado',
      (tester) async {
    remoto.semNfe = true;
    remoto.extra = {
      'etapa': 'contando',
      'contagens': [
        {
          'produtoId': 5,
          'quantidade': '3',
          'referenciaId': 77,
          'referenciaNome': 'Vestido Luna',
          'corId': 1,
          'corNome': 'Preto',
          'tamanhoId': 2,
          'tamanhoNome': 'M',
        },
      ],
      'totais': {'nfe': 0, 'contado': 3},
      'conferencia': {
        'totalContado': 3,
        'totalLido': 2,
        'itens': [
          {'produtoId': 5, 'contado': 3, 'lido': 2, 'situacao': 'parcial'},
        ],
      },
    };
    await abrir(tester);
    await tester.tap(find.byKey(const Key('entrada_grupo_77')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('contagem_1_2')), '1');
    await tester.pump();
    expect(find.byKey(const Key('painel_aviso_lido')), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'SALVAR')).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('contagem_1_2')), '2');
    await tester.pump();
    expect(find.byKey(const Key('painel_aviso_lido')), findsNothing);
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'SALVAR')).onPressed,
      isNotNull,
    );
  });

  testWidgets('contagem sem referência: abre em Associar e bloqueia Etiquetas',
      (tester) async {
    remoto
      ..semNfe = true
      ..comLivre = true;
    await abrir(tester);

    expect(find.text('Passo 2 de 5 · Associar'), findsOneWidget);
    expect(find.textContaining('As etiquetas liberam quando todos'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.descendant(
            of: find.byKey(const Key('associar_imprimir_etiquetas')),
            matching: find.byType(FilledButton),
          ))
          .onPressed,
      isNull,
    );

    // trilha completa -> Etiquetas: continua bloqueada
    await tester.tap(find.byKey(const Key('trilha_segmentos')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trilha_passo_2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('etiquetas_bloqueio')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.descendant(
            of: find.byKey(const Key('etiquetas_imprimir')),
            matching: find.byType(FilledButton),
          ))
          .onPressed,
      isNull,
    );
  });

  testWidgets('associar a uma referência existente', (tester) async {
    remoto
      ..semNfe = true
      ..comLivre = true;
    await abrir(tester);

    await tester.tap(find.byKey(const Key('escolher_referencia')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entrada_associar_Vestido Luna')));
    await tester.pumpAndSettle();

    expect(remoto.associados, [1]);
    expect(remoto.associadoRef, 77);
    // associou tudo -> segue para Etiquetas
    expect(find.text('Passo 3 de 5 · Etiquetas'), findsOneWidget);
  });

  testWidgets('editar após etiquetas: painel mostra só a diferença a imprimir',
      (tester) async {
    remoto.semNfe = true;
    remoto.extra = {
      'etapa': 'contando',
      'contagens': [
        {'produtoId': 5, 'quantidade': '3', 'referenciaId': 77, 'referenciaNome': 'Vestido Luna', 'corId': 1, 'corNome': 'Preto', 'tamanhoId': 2, 'tamanhoNome': 'M'},
      ],
      'totais': {'nfe': 0, 'contado': 3},
      'etiquetas': {'impressasEm': '2026-10-08T09:31:00-03:00', 'impressasPorProduto': {'5': 3}},
    };
    await abrir(tester);
    await tester.tap(find.byKey(const Key('entrada_grupo_77')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('painel_aviso_etiquetas')), findsOneWidget);
    expect(find.text('SALVAR · IMPRIMIR 0'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('contagem_1_2')), '5');
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    expect(find.text('SALVAR · IMPRIMIR 2'), findsOneWidget);
    await tester.tap(find.text('SALVAR · IMPRIMIR 2'));
    await tester.pumpAndSettle();
    expect(remoto.contagemEnviada!.single.quantidade, 5);
  });

  Map<String, dynamic> variacoes() => {
        'etapa': 'associando',
        'contagensLivres': [
          {'id': 10, 'descricao': 'Vestido Luna', 'corId': 5, 'tamanhoId': 6, 'quantidade': '2', 'referenciaId': 77, 'referenciaNome': 'Vestido Luna'},
          {'id': 11, 'descricao': 'Vestido Luna', 'corId': 5, 'tamanhoId': 7, 'quantidade': '1', 'referenciaId': 77, 'referenciaNome': 'Vestido Luna'},
          {'id': 12, 'descricao': 'Body Aurora', 'corId': 5, 'tamanhoId': 6, 'quantidade': '4', 'referenciaId': 88, 'referenciaNome': 'Body Aurora'},
          {'id': 13, 'descricao': 'Peça sem ref', 'corId': 1, 'tamanhoId': 2, 'quantidade': '3'},
        ],
      };

  testWidgets('Associar: variações novas por referência, botão manda só os ids',
      (tester) async {
    remoto
      ..semNfe = true
      ..extra = variacoes();
    await abrir(tester);

    expect(find.text('VARIAÇÕES NOVAS · cadastrar'), findsOneWidget);
    expect(find.text('Esta cor/tamanho ainda não existe para a referência.'),
        findsNWidgets(2));
    expect(find.text('CADASTRAR 2 VARIAÇÕES'), findsOneWidget);
    expect(find.text('CADASTRAR VARIAÇÃO'), findsOneWidget);
    expect(find.byKey(const Key('cadastrar_todas_variacoes')), findsOneWidget);
    // sem referência continua como antes
    expect(find.byKey(const Key('grupo_associar_Peça sem ref')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('cadastrar_variacao_77'))).height,
        inInclusiveRange(50, 52));

    await tester.tap(find.byKey(const Key('cadastrar_variacao_77')));
    await tester.pumpAndSettle();
    expect(remoto.associados, [10, 11]);
    expect(remoto.associadoRef, isNull);
    expect(remoto.associadoCategoria, isNull);
  });

  testWidgets('Associar: CADASTRAR TODAS manda os ids de todas as variações',
      (tester) async {
    remoto
      ..semNfe = true
      ..extra = variacoes();
    await abrir(tester);
    await tester.ensureVisible(find.byKey(const Key('cadastrar_todas_variacoes')));
    await tester.tap(find.byKey(const Key('cadastrar_todas_variacoes')));
    await tester.pumpAndSettle();
    expect(remoto.associados, [10, 11, 12]);
  });

  testWidgets('Contar separa variação nova de sem referência', (tester) async {
    remoto
      ..semNfe = true
      ..extra = {...variacoes(), 'etapa': 'contando'};
    await abrir(tester);

    expect(find.text('VARIAÇÃO NOVA · cadastrar no passo 2'), findsOneWidget);
    expect(find.byKey(const Key('entrada_variacao_77')), findsOneWidget);
    expect(find.byKey(const Key('entrada_variacao_88')), findsOneWidget);
    expect(find.byKey(const Key('entrada_sem_ref_Peça sem ref')), findsOneWidget);
    expect(find.byKey(const Key('entrada_sem_ref_Vestido Luna')), findsNothing);
    expect(find.text('1 sem referência'), findsOneWidget);
    expect(find.text('3 variações a cadastrar'), findsOneWidget);
    expect(find.text('TERMINEI · ASSOCIAR 4'), findsOneWidget);

    // tocar reabre o painel COM referência dessa referência
    await tester.tap(find.byKey(const Key('entrada_variacao_77')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('painel_fechar')), findsOneWidget);
    expect(find.byKey(const Key('contagem_5_6')), findsOneWidget);
    expect(find.byKey(const Key('contagem_5_7')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('contagem_5_6')), '5');
    FocusManager.instance.primaryFocus?.unfocus(); // com foco o rodapé some (C3)
    await tester.pump();
    await tester.tap(find.text('SALVAR'));
    await tester.pumpAndSettle();
    expect(remoto.contagemEnviada!.map((e) => (e.referenciaId, e.corId, e.tamanhoId, e.quantidade)),
        containsAll([(77, 5, 6, 5.0), (77, 5, 7, 1.0)]));
  });

  testWidgets('Criar referência nova abre o wizard pré-preenchido e associa o id',
      (tester) async {
    remoto
      ..semNfe = true
      ..extra = {
        'etapa': 'associando',
        'contagensLivres': [
          {'id': 20, 'descricao': 'Body rendado vinho', 'corId': 5, 'tamanhoId': 6, 'quantidade': '3'},
          {'id': 21, 'descricao': 'Body rendado vinho', 'corId': 5, 'tamanhoId': 7, 'quantidade': '2'},
          {'id': 22, 'descricao': 'Body rendado vinho', 'corId': 8, 'tamanhoId': 6, 'quantidade': '1'},
        ],
      };
    retornoCadastro = 99;
    await abrir(tester);

    await tester.tap(find.text('Criar referência nova'));
    await tester.pumpAndSettle();
    // não há mais formulário mínimo (nome + categoria)
    expect(find.text('NOME DA REFERÊNCIA'), findsNothing);
    expect(find.text('seletor categoria'), findsNothing);

    await tester.tap(
        find.byKey(const Key('entrada_criar_referencia_Body rendado vinho')));
    await tester.pumpAndSettle();
    final a = argsCadastro as Map;
    expect(a['nome'], 'Body rendado vinho');
    expect(a['corIds'], [5, 8]);
    expect(a['tamanhoIds'], [6, 7]);

    await tester.tap(find.byKey(const Key('fecha_wizard')));
    await tester.pumpAndSettle();
    expect(remoto.associados, [20, 21, 22]);
    expect(remoto.associadoRef, 99);
    expect(remoto.associadoCategoria, isNull);
    expect(find.text('“Body rendado vinho” associado à REF 99.'), findsOneWidget);
    expect(find.text('Abrir referência'), findsOneWidget);
  });

  testWidgets('Sem PRDFM003: criar referência nova desabilitado com aviso',
      (tester) async {
    remoto
      ..semNfe = true
      ..comLivre = true;
    permissoes = {'PRDFM008'};
    await abrir(tester);

    expect(find.byKey(const Key('sem_permissao_referencia')), findsOneWidget);
    await tester.tap(find.text('Criar referência nova'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('entrada_criar_referencia_Vestido Luna')),
        findsNothing);
    expect(find.byKey(const Key('entrada_associar_Vestido Luna')),
        findsOneWidget);
  });

  testWidgets('Com PRDFM003: sem aviso e criar referência disponível',
      (tester) async {
    remoto
      ..semNfe = true
      ..comLivre = true;
    await abrir(tester);

    expect(find.byKey(const Key('sem_permissao_referencia')), findsNothing);
    await tester.tap(find.text('Criar referência nova'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entrada_criar_referencia_Vestido Luna')),
        findsOneWidget);
  });

  testWidgets('Sem PRDFM008: cadastrar variação desabilitado', (tester) async {
    remoto
      ..semNfe = true
      ..extra = variacoes();
    permissoes = {'PRDFM003'};
    await abrir(tester);

    expect(find.byKey(const Key('sem_permissao_variacao')), findsNWidgets(2));
    final b = tester.widget<FilledButton>(find.descendant(
        of: find.byKey(const Key('cadastrar_variacao_77')),
        matching: find.byType(FilledButton)));
    expect(b.onPressed, isNull);
  });

  testWidgets('Criar referência nova: wizard cancelado não associa nada',
      (tester) async {
    remoto
      ..semNfe = true
      ..comLivre = true;
    retornoCadastro = null;
    await abrir(tester);

    await tester.tap(find.text('Criar referência nova'));
    await tester.pumpAndSettle();
    await tester.tap(
        find.byKey(const Key('entrada_criar_referencia_Vestido Luna')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fecha_wizard')));
    await tester.pumpAndSettle();
    expect(argsCadastro, isNotNull);
    expect(remoto.associados, isNull);
    expect(find.byKey(const Key('aviso_tentar_de_novo')), findsOneWidget);
    expect(
      find.textContaining('Referência não cadastrada. “Vestido Luna” continua'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('aviso_usar_existente')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('aviso_tentar_de_novo')), findsNothing);
  });

  Map<String, dynamic> conferindo() => {
        'etapa': 'conferindo',
        'etiquetas': {'puladas': true},
        'conferencia': {
          'totalContado': 4,
          'totalLido': 0,
          'itens': [
            {'produtoId': 5, 'codigoDeBarras': 'A', 'descricao': 'Calcinha', 'cor': 'Preto', 'tamanho': 'M', 'contado': 4, 'lido': 0},
          ],
        },
      };

  Future<void> bipar(WidgetTester tester, String codigo) async {
    await tester.enterText(find.byType(TextField).first, codigo);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    for (var i = 0; i < 3; i++) {
      await tester.pump();
    }
  }

  testWidgets('Conferir no shell: bipes são locais e ENVIAR E REVISAR manda 1 lote',
      (tester) async {
    remoto
      ..semNfe = true
      ..extra = conferindo();
    await abrir(tester);
    expect(find.text('Passo 4 de 5 · Conferir'), findsOneWidget);

    await bipar(tester, 'A');
    await bipar(tester, 'A');
    expect(find.text('2 na fila · salvas no aparelho'), findsOneWidget);
    expect(find.text('2 de 4 peças'), findsOneWidget);
    expect(remoto.lotes, isEmpty);

    await tester.tap(find.text('ENVIAR E REVISAR'));
    await tester.pumpAndSettle();
    expect(remoto.lotes, [
      {5: 2},
    ]);
    expect(find.text('Passo 5 de 5 · Faturar'), findsOneWidget);
  });

  Future<void> irParaFaturar(WidgetTester tester) async {
    remoto
      ..semNfe = true
      ..extra = conferindo();
    await abrir(tester);
    for (var i = 0; i < 4; i++) {
      await bipar(tester, 'A');
    }
    await tester.tap(find.text('ENVIAR E REVISAR'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5)); // some o snackbar "Leituras enviadas"
    await tester.pumpAndSettle();
  }

  testWidgets('Faturar: só chama o faturamento ao confirmar na folha',
      (tester) async {
    await irParaFaturar(tester);
    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('faturar_folha')), findsOneWidget);
    expect(find.text('Faturar 4 peças?'), findsOneWidget);
    expect(find.text('Depois de faturar não dá para desfazer.'), findsOneWidget);
    expect(_Faturar.chamadas, 0);

    await tester.tap(find.byKey(const Key('faturar_voltar')));
    await tester.pumpAndSettle();
    expect(_Faturar.chamadas, 0);
    expect(find.byKey(const Key('faturar_folha')), findsNothing);

    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();
    expect(_Faturar.chamadas, 1);
    expect(find.byKey(const Key('faturar_folha')), findsNothing);
  });

  testWidgets('Faturado: conclusão com 3 ações e rotas certas', (tester) async {
    await irParaFaturar(tester);
    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();

    expect(find.text('✓ Entrada #9 faturada'), findsOneWidget);
    expect(find.text('Faturada'), findsOneWidget);
    expect(find.byKey(const Key('conclusao_contagens')), findsOneWidget);
    expect(find.byKey(const Key('conclusao_pedido')), findsOneWidget);
    expect(find.byKey(const Key('conclusao_nova')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('conclusao_pedido')));
    await tester.tap(find.byKey(const Key('conclusao_pedido')));
    await tester.pumpAndSettle();
    expect(rotas, ['/pedido {idPedido: 9}']);
  });

  testWidgets('Faturado: VOLTAR ÀS CONTAGENS abre a lista', (tester) async {
    await irParaFaturar(tester);
    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('conclusao_contagens')));
    await tester.pumpAndSettle();
    expect(rotas, ['/entrada_contagem']);
  });

  testWidgets('Faturado: NOVA CONTAGEM abre a rota de nova contagem',
      (tester) async {
    await irParaFaturar(tester);
    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('conclusao_nova')));
    await tester.pumpAndSettle();
    expect(rotas, ['/entrada_contagem/nova']);
  });

  testWidgets('Faturar com erro: folha continua aberta com TENTAR DE NOVO',
      (tester) async {
    await irParaFaturar(tester);
    _Faturar.falha = true;
    await tester.tap(find.byKey(const Key('revisao_faturar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('faturar_folha')), findsOneWidget);
    expect(find.byKey(const Key('faturar_erro')), findsOneWidget);
    expect(find.text('TENTAR DE NOVO'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    _Faturar.falha = false;
    await tester.tap(find.byKey(const Key('faturar_confirmar')));
    await tester.pumpAndSettle();
    expect(_Faturar.chamadas, 2);
    expect(find.text('✓ Entrada #9 faturada'), findsOneWidget);
  });

  testWidgets('Sair do Conferir com pendência pergunta: continuar, descartar, enviar',
      (tester) async {
    remoto
      ..semNfe = true
      ..extra = conferindo();
    await abrir(tester);
    await bipar(tester, 'A');

    Future<void> tentarSair() async {
      await tester.tap(find.byKey(const Key('trilha_segmentos')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('trilha_passo_0')));
      await tester.pumpAndSettle();
    }

    await tentarSair();
    expect(find.text('Há 1 leitura(s) não enviadas'), findsOneWidget);
    await tester.tap(find.byKey(const Key('saida_continuar')));
    await tester.pumpAndSettle();
    expect(find.text('Passo 4 de 5 · Conferir'), findsOneWidget);
    expect(find.text('1 na fila · salvas no aparelho'), findsOneWidget);

    await tentarSair();
    await tester.tap(find.byKey(const Key('saida_descartar')));
    await tester.pumpAndSettle();
    expect(find.text('Passo 1 de 5 · Contar'), findsOneWidget);
    expect(remoto.lotes, isEmpty);

    // volta, bipa e sai enviando
    await tester.tap(find.byKey(const Key('trilha_segmentos')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trilha_passo_3')));
    await tester.pumpAndSettle();
    await bipar(tester, 'A');
    await tentarSair();
    await tester.tap(find.byKey(const Key('saida_enviar')));
    await tester.pumpAndSettle();
    expect(remoto.lotes, [
      {5: 1},
    ]);
    expect(find.text('Passo 1 de 5 · Contar'), findsOneWidget);
  });

  testWidgets('desktop: trilha em linha e painel inline', (tester) async {
    remoto.semNfe = true;
    await abrir(tester, tamanho: const Size(1200, 900));

    expect(find.byKey(const Key('trilha_segmentos')), findsNothing);
    expect(find.byKey(const Key('trilha_passo_3')), findsOneWidget);
    await tester.tap(find.byKey(const Key('entrada_vazio_contar_ref')));
    await tester.pumpAndSettle();
    // inline: a lista segue visível ao lado do painel
    expect(find.byKey(const Key('painel_fechar')), findsOneWidget);
    expect(find.text('TERMINEI DE CONTAR · ETIQUETAS'), findsOneWidget);
  });
}
