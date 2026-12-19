import 'dart:developer';

import 'package:autenticacao/uses_cases.dart';
import 'package:core/bloc.dart';
import 'package:core/impressora.dart';
import 'package:core/injecoes.dart';
import 'package:core/tema.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:siv_front/data/infra/isar_bootstrap.dart';
import 'package:siv_front/data/infra/pagina_morta.dart';
import 'package:siv_front/hive_storage_types.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'package:siv_front/presentation/bloc/app_bloc/app_bloc.dart';
import 'package:siv_front/injections.dart';
import 'package:siv_front/presentation/bloc/sync_data/sync_data_bloc.dart';
import 'package:siv_front/presentation/widgets/app_shell.dart';
import 'package:siv_front/presentation/widgets/abertura_com_fade.dart';
import 'package:siv_front/presentation/widgets/abertura_decisao.dart';
import 'package:siv_front/presentation/widgets/app_loading_view.dart';
import 'package:siv_front/routes.dart';

//https://apollo-api-stg.coralcloud.app/docs

// DSN vazio = SDK do Sentry desabilitado automaticamente (comportamento
// documentado do pacote, sem log de erro nem envio) -- passa em build/CI
// via `--dart-define=SENTRY_DSN=<dsn>` quando o projeto Sentry existir.
const _sentryDsn = String.fromEnvironment('SENTRY_DSN');

// Mesmo valor usado no upload dos source maps (ver vercel-build.sh). Vazio = deixa o SDK
// derivar o release sozinho (dev local).
const _sentryRelease = String.fromEnvironment('SENTRY_RELEASE');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SentryFlutter.init(
    (options) {
      options.dsn = _sentryDsn;
      if (_sentryRelease.isNotEmpty) options.release = _sentryRelease;
    },
    appRunner: () async {
      // Precisa rodar DENTRO do appRunner, não antes do SentryFlutter.init --
      // o binding e o runApp precisam estar na mesma zone, senão o Flutter
      // acusa "Zone mismatch" (SentryFlutter.init cria uma zone própria pro
      // appRunner). vende
      //  WidgetsFlutterBinding.ensureInitialized();
      try {
        await _bootstrap();
        initPrintingConfigs();
        runApp(MyApp());
        _reportarPaginaMorta();
      } catch (e, s) {
        log(
          'Falha na inicialização do app: $e',
          stackTrace: s,
          name: 'Startup',
        );
        await Sentry.captureException(e, stackTrace: s);
        runApp(AppInitializationErrorApp(error: e, stackTrace: s));
      }
    },
  );
}

// Web: se o navegador matou a página anterior sem aviso (iOS Safari sem memória), manda ao Sentry
// quanto tempo ela vivia e há quanto tempo o usuário tinha voltado a ela.
void _reportarPaginaMorta() {
  final dados = lerPaginaMorta();
  if (dados == null) return;
  Sentry.captureMessage(
    'Navegador encerrou a página sem aviso',
    level: SentryLevel.warning,
    withScope: (scope) {
      scope.fingerprint = ['pagina-morta'];
      scope.setContexts('pagina_morta', dados);
    },
  );
}

// `sl.reset()` + `configs()` não é reentrante: registro no GetIt não é
// idempotente, então duas execuções concorrentes (ex: duplo clique em "Sair
// e limpar dados" na tela de erro) intercalam um `reset` com o `configs` da
// outra e uma tenta registrar um tipo que a outra acabou de registrar,
// estourando "already registered". `_bootstrapping` garante que chamadas
// concorrentes aguardem a mesma execução em vez de rodar em paralelo.
Future<void>? _bootstrapping;

Future<void> _bootstrap() {
  return _bootstrapping ??= _runBootstrap().whenComplete(
    () => _bootstrapping = null,
  );
}

Future<void> _runBootstrap() async {
  await sl.reset();
  await configs();
}

Future<void> configs() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initIsarDatabaseIfNeeded();
  await Hive.initFlutter();
  inicializarStorageDoApp();

  await resolverDependenciasApp();

  Bloc.observer = GlobalBlocObserver();
}

class MyApp extends StatelessWidget {
  final String? routeToTest;
  final NavigationObserver navigationObserver = NavigationObserver();

  MyApp({super.key, this.routeToTest});
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  // No web, um F5 reinicia o app do zero (nova VM/instância) -- sem isso, o
  // Navigator sempre reabria em '/login' ou '/home', descartando a URL atual
  // do browser e a tela em que o usuário estava. `defaultRouteName` reflete a
  // URL corrente só no web (nas outras plataformas vem sempre '/').
  // `_aguardandoRestaurarRotaDoBoot` garante que esse desvio (não navegar pra
  // '/home' quando autenticado) só vale pro primeiro AppAutenticou pós-boot --
  // logins normais depois disso continuam navegando pra '/home' como sempre.
  late final String _initialRoute = _resolverRotaInicial();
  // `Cell` mutável dentro de campo final -- StatelessWidget é @immutable, mas
  // MyApp já é instanciado uma única vez via runApp (comportamento de root
  // singleton), então precisa de um jeito de guardar "já consumi o desvio de
  // boot" sem disparar o lint `must_be_immutable`.
  final _aguardandoRestaurarRotaDoBoot = [true];

  // Estado do AppBloc antes de qualquer evento (o AppIniciou só roda depois do
  // 1º build): enquanto o estado for ESTE mesmo objeto o boot ainda não começou e
  // mostramos a carga -- sem isso o 1º frame desenha a tela de login (branca) e
  // só depois a carga marinho. `identical` (não `==`): o estado final de um
  // boot sem licenciado é igual ao padrão, mas é outro objeto.
  final _estadoInicial = <AppState?>[null];

  // A carga acabou mas ainda é a que está por cima do conteúdo (ver
  // `segurarCarga`), e a última carga desenhada (pra continuar por cima).
  final _veioDaCarga = [false];
  final _ultimaCarga = <Widget?>[null];

  // No web, se a URL do boot já apontava pra uma rota específica (F5 numa
  // tela que não é login/home), a splash cheia de "sincronizando dados" não
  // precisa bloquear a tela -- ela já está certa, o bootstrap só atualiza
  // sessão/permissões em segundo plano.
  bool get _restaurandoRotaEspecifica =>
      _initialRoute != '/login' && _initialRoute != '/home';

  String _resolverRotaInicial() {
    if (kIsWeb) {
      final rotaDaUrl =
          WidgetsBinding.instance.platformDispatcher.defaultRouteName;
      if (rotaDaUrl.isNotEmpty &&
          rotaDaUrl != '/' &&
          rotaDaUrl != '/login' &&
          routes.containsKey(rotaDaUrl)) {
        return rotaDaUrl;
      }
    }

    _estadoInicial[0] = sl<AppBloc>().state;
    return sl<AppBloc>().state.statusAutenticacao ==
            StatusAutenticacao.autenticado
        ? '/home'
        : '/login';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [navigationObserver],
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt', 'BR')],
      locale: const Locale('pt', 'BR'),
      initialRoute: _initialRoute,
      routes: routes,
      navigatorKey: navigatorKey,
      title: 'SIV',
      builder: (context, child) {
        return Overlay(
          initialEntries: [
            OverlayEntry(builder: (context) => _appShellRoot(context, child)),
          ],
        );
      },
      theme: SivTheme.tema,
    );
  }

  Widget _appShellRoot(BuildContext context, Widget? child) {
    return BlocListener<AppBloc, AppState>(
      bloc: sl<AppBloc>(),
      listenWhen: (previous, current) =>
          previous.statusAutenticacao != current.statusAutenticacao,
      listener: (context, state) {
        if (state.statusAutenticacao == StatusAutenticacao.autenticado) {
          final restaurandoRotaDoBoot =
              _aguardandoRestaurarRotaDoBoot[0] && _restaurandoRotaEspecifica;
          _aguardandoRestaurarRotaDoBoot[0] = false;
          if (restaurandoRotaDoBoot) {
            return;
          }

          if (routeToTest != null) {
            _navigateWhenReady(
              (navigator) => navigator.pushNamed(routeToTest!),
            );
          } else {
            _navigateWhenReady(
              (navigator) =>
                  navigator.pushNamedAndRemoveUntil('/home', (route) => false),
            );
          }
        }

        if (state.statusAutenticacao == StatusAutenticacao.naoAutenticao) {
          _navigateWhenReady(
            (navigator) =>
                navigator.pushNamedAndRemoveUntil('/login', (route) => false),
          );
        }
      },
      child: BlocBuilder<AppBloc, AppState>(
        bloc: sl<AppBloc>(),
        builder: (context, state) {
          final bootNaoComecou = identical(state, _estadoInicial[0]);
          if ((state.statusAutenticacao == StatusAutenticacao.carregandoDados ||
                  bootNaoComecou) &&
              !_restaurandoRotaEspecifica) {
            final carga = AppLoadingView(
              etapaAtual: state.etapaAtualInicializacao,
              etapasConcluidas: state.etapasInicializacaoConcluidas,
            );
            _veioDaCarga[0] = true;
            _ultimaCarga[0] = carga;
            return AberturaComFade(carregando: carga);
          }

          final Widget conteudo =
              state.statusAutenticacao == StatusAutenticacao.falhaInicializacao
              ? InitializationErrorView(
                  mensagem:
                      state.mensagemErroInicializacao ??
                      'Não foi possível iniciar o aplicativo.',
                  detalhesTecnicos: state.detalhesErroInicializacao,
                  onRetry: () => sl<AppBloc>().add(AppIniciou()),
                  onSairELimparDados: () =>
                      sl<AppBloc>().add(AppDesautenticou()),
                )
              : AppShell(
                  rotaAtual: navigationObserver.rotaAtual,
                  navigatorKey: navigatorKey,
                  child: child ?? const SizedBox.shrink(),
                );

          // Recém saído da carga: ela continua por cima (opaca) até a
          // navegação inicial chegar ao destino, e só então esmaece.
          return ValueListenableBuilder<String?>(
            valueListenable: navigationObserver.rotaAtual,
            builder: (context, rota, _) {
              final segurar = segurarCarga(
                veioDaCarga: _veioDaCarga[0],
                status: state.statusAutenticacao,
                rotaAtual: rota,
                rotaDeTeste: routeToTest,
              );
              if (!segurar) _veioDaCarga[0] = false;
              return AberturaComFade(
                carregando: segurar ? _ultimaCarga[0] : null,
                conteudo: conteudo,
              );
            },
          );
        },
      ),
    );
  }

  void _navigateWhenReady(void Function(NavigatorState navigator) action) {
    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      action(navigator);
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final delayedNavigator = navigatorKey.currentState;
      if (delayedNavigator != null) {
        action(delayedNavigator);
      }
    });
  }
}

class GlobalBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    log('${bloc.runtimeType} $event', name: 'Test log');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    if (bloc is SyncDataBloc) {
    } else {
      log('${bloc.runtimeType} $change', name: 'Test log');
    }
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    if (bloc is SyncDataBloc) {
    } else {
      log('${bloc.runtimeType} $transition', name: 'Test log');
    }
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    log('${bloc.runtimeType} $error $stackTrace', name: 'Test log');
  }
}

class AppInitializationErrorApp extends StatelessWidget {
  final Object error;
  final StackTrace stackTrace;

  const AppInitializationErrorApp({
    super.key,
    required this.error,
    required this.stackTrace,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: InitializationErrorView(
        mensagem:
            'Não foi possível concluir a inicialização do aplicativo. Verifique a configuração e tente novamente.',
        detalhesTecnicos:
            'Origem: ${error.runtimeType}\n\nErro: $error\n\nStack trace:\n$stackTrace',
        onSairELimparDados: _sairELimparDados,
      ),
    );
  }

  // Falha ocorreu antes (ou durante) a resolução de dependências -- sem
  // garantia de que `sl` já tenha o que `Deslogar` precisa. Refaz o boot do
  // zero (mesmo caminho de `main()`) e só então limpa a sessão/dados locais,
  // best-effort: se o boot falhar de novo, cai numa nova tela de erro igual
  // a essa em vez de travar.
  Future<void> _sairELimparDados() async {
    try {
      await _bootstrap();
      await sl<Deslogar>().call();
      runApp(MyApp());
    } catch (e, s) {
      log('Falha ao limpar dados locais: $e', stackTrace: s, name: 'Startup');
      runApp(AppInitializationErrorApp(error: e, stackTrace: s));
    }
  }
}

class InitializationErrorView extends StatelessWidget {
  final String mensagem;
  final String? detalhesTecnicos;
  final VoidCallback? onRetry;
  final VoidCallback? onSairELimparDados;

  const InitializationErrorView({
    super.key,
    required this.mensagem,
    this.detalhesTecnicos,
    this.onRetry,
    this.onSairELimparDados,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 56,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Falha ao iniciar o aplicativo',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    mensagem,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (onRetry != null)
                        FilledButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => _mostrarDetalhes(context),
                        icon: const Icon(Icons.bug_report_outlined),
                        label: const Text('Informações técnicas'),
                      ),
                      if (onSairELimparDados != null)
                        OutlinedButton.icon(
                          onPressed: onSairELimparDados,
                          icon: const Icon(Icons.logout),
                          label: const Text('Sair e limpar dados'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarDetalhes(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Informações técnicas'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: SelectableText(
                detalhesTecnicos?.trim().isNotEmpty == true
                    ? detalhesTecnicos!
                    : 'Sem detalhes técnicos disponíveis.',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }
}

class NavigationObserver extends RouteObserver<ModalRoute<void>> {
  /// Nome da rota visível no topo da pilha -- usado pela [AppShell] pra
  /// destacar o item ativo no menu lateral sem precisar reconstruir a
  /// árvore de widgets a cada navegação.
  ///
  /// Só páginas ([PageRoute]) entram aqui. Diálogos e bottom sheets são
  /// rotas sem nome: se atualizassem [rotaAtual] para `null`, a [AppShell]
  /// tiraria a casca (Scaffold/Material) enquanto o diálogo está aberto e as
  /// telas por baixo quebrariam com "No Material widget found".
  final ValueNotifier<String?> rotaAtual = ValueNotifier(null);

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) rotaAtual.value = route.settings.name;
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute) rotaAtual.value = previousRoute?.settings.name;
    log('Popped route: ${route.settings.name}', name: 'Navigation');
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) rotaAtual.value = newRoute.settings.name;
    log(
      'Replaced route: ${oldRoute?.settings.name} with ${newRoute?.settings.name}',
      name: 'Navigation',
    );
  }
}
