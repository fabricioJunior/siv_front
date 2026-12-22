import 'package:core/frete_portas.dart';
import 'package:core/injecoes.dart';
import 'package:entregas/data.dart';
import 'package:entregas/presentation.dart';
import 'package:entregas/use_cases.dart';

void resolverEntregasInjections() {
  _remoteDataSources();
  _repositories();
  _useCases();
  _presentation();
}

void _remoteDataSources() {
  sl.registerFactory<IIntegracaoEntregaRemoteDataSource>(
    () => IntegracaoEntregaRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IFreteRemoteDataSource>(
    () => FreteRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IFreteGratisRemoteDataSource>(
    () => FreteGratisRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IFreteMotoboyRemoteDataSource>(
    () => FreteMotoboyRemoteDataSource(informacoesParaRequest: sl()),
  );
}

void _repositories() {
  sl.registerFactory<IFreteGratisRepository>(
    () => FreteGratisRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IFreteMotoboyRepository>(
    () => FreteMotoboyRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IFreteRepository>(
    () => FreteRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IIntegracaoEntregaRepository>(
    () => IntegracaoEntregaRepository(remoteDataSource: sl()),
  );
}

void _useCases() {
  sl.registerFactory<ListarTabelasFreteMotoboy>(
    () => ListarTabelasFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<ObterTabelaFreteMotoboy>(
    () => ObterTabelaFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<SalvarTabelaFreteMotoboy>(
    () => SalvarTabelaFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<ExcluirTabelaFreteMotoboy>(
    () => ExcluirTabelaFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<SalvarLinhaFreteMotoboy>(
    () => SalvarLinhaFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<ExcluirLinhaFreteMotoboy>(
    () => ExcluirLinhaFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<ListarCanaisFreteMotoboy>(
    () => ListarCanaisFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<VincularCanalFreteMotoboy>(
    () => VincularCanalFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<ListarConfiguracoesFreteGratis>(
    () => ListarConfiguracoesFreteGratis(repository: sl()),
  );
  sl.registerFactory<SalvarConfiguracaoFreteGratis>(
    () => SalvarConfiguracaoFreteGratis(repository: sl()),
  );
  sl.registerFactory<SimularAnuncioFreteGratis>(
    () => SimularAnuncioFreteGratis(repository: sl(), sessao: sl()),
  );
  sl.registerFactory<PortaAvaliarFreteGratis>(
    () => AvaliarFreteGratis(repository: sl()),
  );
  sl.registerFactory<PortaCotarFreteMotoboy>(
    () => CotarFreteMotoboy(repository: sl()),
  );
  sl.registerFactory<RecuperarConfiguracaoFrete>(
    () => RecuperarConfiguracaoFrete(repository: sl()),
  );
  sl.registerFactory<ListarTransportadorasFrete>(
    () => ListarTransportadorasFrete(repository: sl()),
  );
  sl.registerFactory<ListarAgenciasFrete>(
    () => ListarAgenciasFrete(repository: sl()),
  );
  sl.registerFactory<SalvarIntegracaoFrete>(
    () => SalvarIntegracaoFrete(repository: sl()),
  );
  sl.registerFactory<ObterUrlAutorizacaoFrete>(
    () => ObterUrlAutorizacaoFrete(repository: sl()),
  );
  sl.registerFactory<SalvarTransportadorasFrete>(
    () => SalvarTransportadorasFrete(repository: sl()),
  );
  sl.registerFactory<RecuperarConfiguracaoEntrega>(
    () => RecuperarConfiguracaoEntrega(repository: sl()),
  );
  sl.registerFactory<SalvarConfiguracaoEntrega>(
    () => SalvarConfiguracaoEntrega(repository: sl()),
  );
  sl.registerFactory<EstimarEntrega>(
    () => EstimarEntrega(repository: sl()),
  );
  sl.registerFactory<ObterSaldoEntrega>(
    () => ObterSaldoEntrega(repository: sl()),
  );
  sl.registerFactory<AbrirSolicitacaoEntrega>(
    () => AbrirSolicitacaoEntrega(repository: sl()),
  );
  sl.registerFactory<ObterRastreioEntrega>(
    () => ObterRastreioEntrega(repository: sl()),
  );
  sl.registerFactory<CancelarSolicitacaoEntrega>(
    () => CancelarSolicitacaoEntrega(repository: sl()),
  );
}

void _presentation() {
  sl.registerFactory<FreteMotoboyBloc>(
    () => FreteMotoboyBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<FreteGratisBloc>(() => FreteGratisBloc(sl(), sl(), sl()));
  sl.registerFactory<ConfiguracaoFreteBloc>(
    () => ConfiguracaoFreteBloc(sl(), sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<ConfiguracaoEntregaBloc>(
    () => ConfiguracaoEntregaBloc(sl(), sl()),
  );
  sl.registerFactory<ChamarEntregadorBloc>(
    () => ChamarEntregadorBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );
}
