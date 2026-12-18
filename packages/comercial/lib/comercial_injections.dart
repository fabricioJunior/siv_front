import 'package:comercial/data.dart';
import 'package:comercial/presentation.dart';
import 'package:comercial/use_cases.dart';
import 'package:core/injecoes.dart';
import 'package:core/leitor/data_source/i_leitor_data_datasource.dart';
import 'package:promocoes/use_cases.dart';

void resolverComercialInjections() {
  _remoteDataSources();
  _repositories();
  _useCases();
  _presentation();
}

void _remoteDataSources() {
  sl.registerFactory<IReceberRomaneioNoCaixaRemoteDataSource>(
    () => ReceberRomaneioNoCaixaRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<ICorrigirFormaDePagamentoRemoteDataSource>(
    () => CorrigirFormaDePagamentoRemoteDataSource(
      informacoesParaRequest: sl(),
    ),
  );

  sl.registerFactory<ICriarVendaCompletaRemoteDataSource>(
    () => CriarVendaCompletaRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<ICreditoDevolucaoRemoteDataSource>(
    () => CreditoDevolucaoRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<ISaldoTotalCreditoDevolucaoRemoteDataSource>(
    () => SaldoTotalCreditoDevolucaoRemoteDataSource(
        informacoesParaRequest: sl()),
  );

  sl.registerFactory<IPedidosRemoteDataSource>(
    () => PedidosRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IPedidoEntradaRemoteDataSource>(
    () => PedidoEntradaRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IFotosLivresRemoteDataSource>(
    () => FotosLivresRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IRelatorioPedidosContagemRemoteDataSource>(
    () => RelatorioPedidosContagemRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IPedidoItemRemoteDataSource>(
    () => PedidoItemRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IRomaneiosRemoteDataSource>(
    () => RomaneiosRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IImportacaoPedidoTransferenciaRemoteDataSource>(
    () => ImportacaoPedidoTransferenciaRemoteDataSource(
      informacoesParaRequest: sl(),
    ),
  );

  sl.registerFactory<IImportacaoVendaRemoteDataSource>(
    () => ImportacaoVendaRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IIntegracaoFiscalRemoteDataSource>(
    () => IntegracaoFiscalRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IRelatorioRemoteDataSource>(
    () => RelatorioRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IConsignacoesRemoteDataSource>(
    () => ConsignacoesRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IFidelidadeRemoteDataSource>(
    () => FidelidadeRemoteDataSource(informacoesParaRequest: sl()),
  );

  sl.registerFactory<IEcommerceRemoteDataSource>(
    () => EcommerceRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IEcommerceBannersRemoteDataSource>(
    () => EcommerceBannersRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IEcommerceChavesMcpRemoteDataSource>(
    () => EcommerceChavesMcpRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IListaPersonalizadaRemoteDataSource>(
    () => ListaPersonalizadaRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IEcommerceVitrineRemoteDataSource>(
    () => EcommerceVitrineRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IEcommerceLinksRemoteDataSource>(
    () => EcommerceLinksRemoteDataSource(informacoesParaRequest: sl()),
  );
  sl.registerFactory<IListasGruposRemoteDataSource>(
    () => ListasGruposRemoteDataSource(informacoesParaRequest: sl()),
  );
}

void _repositories() {
  sl.registerFactory<IPedidosRepository>(
    () => PedidosRepository(
      remoteDataSource: sl(),
      pedidoItemRemoteDataSource: sl(),
    ),
  );

  sl.registerFactory<ICreditoDevolucaoRepository>(
    () => CreditoDevolucaoRepository(
      remoteDataSource: sl(),
      saldoTotalRemoteDataSource: sl(),
    ),
  );

  sl.registerFactory<IRomaneiosRepository>(
    () => RomaneiosRepository(
      remoteDataSource: sl(),
      caixasRemoteDataSource: sl(),
      corrigirFormaDePagamentoRemoteDataSource: sl(),
      criarVendaCompletaRemoteDataSource: sl(),
    ),
  );

  sl.registerFactory<IIntegracaoFiscalRepository>(
    () => IntegracaoFiscalRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IRelatorioRepository>(
    () => RelatorioRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IOrcamentoRepository>(
    () => OrcamentoRepository(
      salvarListaDeProdutosCompartilhada: sl(),
      removerProdutosDaListaCompartilhada: sl(),
      recuperarListaDeProdutosCompartilhada: sl(),
      removerListaDeProdutosCompartilhada: sl(),
      leitorDataDatasource: sl<ILeitorDataDatasource>(),
    ),
  );

  sl.registerFactory<IConsignacoesRepository>(
    () => ConsignacoesRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IFidelidadeRepository>(
    () => FidelidadeRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IEcommerceRepository>(
    () => EcommerceRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IEcommerceVitrineRepository>(
    () => EcommerceVitrineRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IEcommerceLinksRepository>(
    () => EcommerceLinksRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IListasGruposRepository>(
    () => ListasGruposRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IEcommerceBannersRepository>(
    () => EcommerceBannersRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IEcommerceChavesMcpRepository>(
    () => EcommerceChavesMcpRepository(remoteDataSource: sl()),
  );
  sl.registerFactory<IListaPersonalizadaRepository>(
    () => ListaPersonalizadaRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IImportacaoPedidoTransferenciaRepository>(
    () => ImportacaoPedidoTransferenciaRepository(remoteDataSource: sl()),
  );

  sl.registerFactory<IImportacaoVendaRepository>(
    () => ImportacaoVendaRepository(remoteDataSource: sl()),
  );
}

void _useCases() {
  sl.registerFactory<RecuperarPedidos>(
      () => RecuperarPedidos(repository: sl()));
  sl.registerFactory<ContarPedidosPorSituacao>(
      () => ContarPedidosPorSituacao(repository: sl()));
  sl.registerFactory<RecuperarPedido>(() => RecuperarPedido(repository: sl()));
  sl.registerFactory<CriarPedido>(() => CriarPedido(repository: sl()));
  sl.registerFactory<AtualizarPedido>(() => AtualizarPedido(repository: sl()));
  sl.registerFactory<AplicarDescontoPedido>(
    () => AplicarDescontoPedido(repository: sl()),
  );
  sl.registerFactory<AplicarDescontosPromocionaisPedido>(
    () => AplicarDescontosPromocionaisPedido(repository: sl()),
  );
  sl.registerFactory<SalvarOpcoesFiscaisPedido>(
    () => SalvarOpcoesFiscaisPedido(repository: sl()),
  );
  sl.registerFactory<ConferirPedido>(() => ConferirPedido(repository: sl()));
  sl.registerFactory<MarcarConferido>(() => MarcarConferido(repository: sl()));
  sl.registerFactory<FaturarPedido>(
    () => FaturarPedido(
      repository: sl(),
      recuperarCaixaAberto: sl(),
      sessao: sl(),
    ),
  );
  sl.registerFactory<CancelarPedido>(() => CancelarPedido(repository: sl()));
  sl.registerFactory<AdicionarPagamentoPedido>(
    () => AdicionarPagamentoPedido(repository: sl()),
  );
  sl.registerFactory<RemoverPagamentoPedido>(
    () => RemoverPagamentoPedido(repository: sl()),
  );
  sl.registerFactory<ListarPagamentosPedido>(
    () => ListarPagamentosPedido(repository: sl()),
  );
  sl.registerFactory<ConfirmarPagamentoPedido>(
    () => ConfirmarPagamentoPedido(repository: sl()),
  );
  sl.registerFactory<AtualizarValorParaTrocoPagamentoPedido>(
    () => AtualizarValorParaTrocoPagamentoPedido(repository: sl()),
  );
  sl.registerFactory<ChamarEntregadorPedido>(
    () => ChamarEntregadorPedido(repository: sl()),
  );
  sl.registerFactory<ConfirmarEntregaPedido>(
    () => ConfirmarEntregaPedido(repository: sl()),
  );
  sl.registerFactory<ConfirmarRetiradaPedido>(
    () => ConfirmarRetiradaPedido(repository: sl()),
  );
  sl.registerFactory<ConfirmarRetiradaLotePedido>(
    () => ConfirmarRetiradaLotePedido(repository: sl()),
  );
  sl.registerFactory<ListarRetiradaPendentesPedido>(
    () => ListarRetiradaPendentesPedido(repository: sl()),
  );
  sl.registerFactory<CriarTaxaEntregaPedido>(
    () => CriarTaxaEntregaPedido(repository: sl()),
  );
  sl.registerFactory<ListarEventosPedido>(
    () => ListarEventosPedido(repository: sl()),
  );
  sl.registerFactory<ListarItensPedido>(
    () => ListarItensPedido(repository: sl()),
  );
  sl.registerFactory<AdicionarItemPedido>(
    () => AdicionarItemPedido(repository: sl()),
  );
  sl.registerFactory<RemoverItemPedido>(
    () => RemoverItemPedido(repository: sl()),
  );
  sl.registerFactory<ConferirItemPedido>(
    () => ConferirItemPedido(repository: sl()),
  );
  sl.registerFactory<ConferirItemPedidoPorCodigo>(
    () => ConferirItemPedidoPorCodigo(repository: sl()),
  );
  sl.registerFactory<AssumirPedido>(
    () => AssumirPedido(repository: sl()),
  );
  sl.registerFactory<ConverterPedidoParaBalcao>(
    () => ConverterPedidoParaBalcao(repository: sl()),
  );
  sl.registerFactory<ReenviarEmailPedido>(
    () => ReenviarEmailPedido(repository: sl()),
  );
  sl.registerFactory<ReenviarEmailEmbaladoPedido>(
    () => ReenviarEmailEmbaladoPedido(repository: sl()),
  );
  sl.registerFactory<LinkCompartilhamentoPedido>(
    () => LinkCompartilhamentoPedido(repository: sl()),
  );
  sl.registerFactory<EmbalarPedido>(
    () => EmbalarPedido(repository: sl()),
  );

  sl.registerFactory<CarregarResumoPagamentosRealizados>(
    () => CarregarResumoPagamentosRealizados(recuperarLista: sl()),
  );

  sl.registerFactory<BuscarCreditoDevolucaoMovimentacoes>(
    () => BuscarCreditoDevolucaoMovimentacoes(repository: sl()),
  );

  sl.registerFactory<GetCreditosTransferiveis>(
    () => GetCreditosTransferiveis(repository: sl()),
  );

  sl.registerFactory<TransferirCreditosDevolucao>(
    () => TransferirCreditosDevolucao(repository: sl()),
  );

  sl.registerFactory<BuscarSaldoCreditoDevolucao>(
    () => BuscarSaldoCreditoDevolucao(repository: sl()),
  );

  sl.registerFactory<BuscarCreditosDevolucao>(
    () => BuscarCreditosDevolucao(repository: sl()),
  );

  sl.registerFactory<BuscarResumoCreditoDevolucao>(
    () => BuscarResumoCreditoDevolucao(repository: sl()),
  );

  sl.registerFactory<AdicionarCreditoAvulso>(
    () => AdicionarCreditoAvulso(repository: sl()),
  );

  sl.registerFactory<RemoverCreditoDevolucao>(
    () => RemoverCreditoDevolucao(repository: sl()),
  );

  sl.registerFactory<ExpirarCreditoDevolucao>(
    () => ExpirarCreditoDevolucao(repository: sl()),
  );

  sl.registerFactory<VerificarElegibilidadeFidelidade>(
    () => VerificarElegibilidadeFidelidade(repository: sl()),
  );

  sl.registerFactory<RecuperarOpcoesResgatePontos>(
    () => RecuperarOpcoesResgatePontos(repository: sl()),
  );

  sl.registerFactory<RecuperarRomaneios>(
    () => RecuperarRomaneios(repository: sl()),
  );
  sl.registerFactory<RecuperarRomaneio>(
      () => RecuperarRomaneio(repository: sl()));
  sl.registerFactory<RecuperarItensRomaneio>(
    () => RecuperarItensRomaneio(repository: sl()),
  );
  sl.registerFactory<RecuperarItensDevolvidosRomaneio>(
    () => RecuperarItensDevolvidosRomaneio(repository: sl()),
  );
  sl.registerFactory<CriarRomaneio>(() => CriarRomaneio(repository: sl()));
  sl.registerFactory<AtualizarRomaneio>(
    () => AtualizarRomaneio(repository: sl()),
  );
  sl.registerFactory<AdicionarItemRomaneio>(
    () => AdicionarItemRomaneio(repository: sl()),
  );
  sl.registerFactory<RemoverItemRomaneio>(
    () => RemoverItemRomaneio(repository: sl()),
  );
  sl.registerFactory<AtualizarObservacaoRomaneio>(
    () => AtualizarObservacaoRomaneio(repository: sl()),
  );
  sl.registerFactory<AtualizarVendedorRomaneio>(
    () => AtualizarVendedorRomaneio(repository: sl()),
  );
  sl.registerFactory<FinalizarRomaneio>(
    () => FinalizarRomaneio(repository: sl()),
  );
  sl.registerFactory<CorrigirFormaDePagamentoRomaneio>(
    () => CorrigirFormaDePagamentoRomaneio(repository: sl()),
  );
  sl.registerFactory<CriarVendaCompleta>(
    () => CriarVendaCompleta(repository: sl()),
  );

  sl.registerFactory<ReceberRomaneioNoCaixa>(
    () => ReceberRomaneioNoCaixa(repository: sl()),
  );

  sl.registerFactory<ListarDocumentosFiscais>(
    () => ListarDocumentosFiscais(repository: sl()),
  );
  sl.registerFactory<GetResumoFiscal>(
    () => GetResumoFiscal(repository: sl()),
  );
  sl.registerFactory<GetDocumentoFiscalDetalhe>(
    () => GetDocumentoFiscalDetalhe(sl()),
  );
  sl.registerFactory<GetConfiguracaoFiscal>(
    () => GetConfiguracaoFiscal(repository: sl()),
  );
  sl.registerFactory<SalvarConfiguracaoFiscal>(
    () => SalvarConfiguracaoFiscal(repository: sl()),
  );
  sl.registerFactory<EnviarCertificadoFiscal>(
    () => EnviarCertificadoFiscal(repository: sl()),
  );
  sl.registerFactory<ExcluirCertificadoFiscal>(
    () => ExcluirCertificadoFiscal(repository: sl()),
  );
  sl.registerFactory<ReprocessarDocumentoFiscal>(
    () => ReprocessarDocumentoFiscal(repository: sl()),
  );
  sl.registerFactory<BaixarXmlDocumentoFiscal>(
    () => BaixarXmlDocumentoFiscal(repository: sl()),
  );
  sl.registerFactory<ReenviarEmailDocumentoFiscal>(
    () => ReenviarEmailDocumentoFiscal(repository: sl()),
  );

  sl.registerFactory<GetRelatorioFaturamento>(
    () => GetRelatorioFaturamento(sl()),
  );
  sl.registerFactory<GetRelatorioMovimentacoes>(
    () => GetRelatorioMovimentacoes(sl()),
  );
  sl.registerFactory<GetRelatorioFrequenciaClientes>(
    () => GetRelatorioFrequenciaClientes(sl()),
  );
  sl.registerFactory<GetRelatorioFaturamentoComparativo>(
    () => GetRelatorioFaturamentoComparativo(sl()),
  );
  sl.registerFactory<GetRelatorioCurvaAbc>(
    () => GetRelatorioCurvaAbc(sl()),
  );
  sl.registerFactory<GetRelatorioClientesAtivos>(
    () => GetRelatorioClientesAtivos(sl()),
  );
  sl.registerFactory<GetRelatorioComprasClientes>(
    () => GetRelatorioComprasClientes(sl()),
  );
  sl.registerFactory<GetRelatorioVendasPorFuncionario>(
    () => GetRelatorioVendasPorFuncionario(sl()),
  );
  sl.registerFactory<GetRelatorioPontosFidelidade>(
    () => GetRelatorioPontosFidelidade(sl()),
  );
  sl.registerFactory<GetRelatorioClientesAniversariantes>(
    () => GetRelatorioClientesAniversariantes(sl()),
  );
  sl.registerFactory<GetComprasDoCliente>(
    () => GetComprasDoCliente(sl()),
  );

  sl.registerFactory<SalvarOrcamento>(
    () => SalvarOrcamento(repository: sl()),
  );
  sl.registerFactory<ListarOrcamentos>(
    () => ListarOrcamentos(repository: sl()),
  );
  sl.registerFactory<ExcluirOrcamento>(
    () => ExcluirOrcamento(repository: sl()),
  );
  sl.registerFactory<CarregarOrcamento>(
    () => CarregarOrcamento(repository: sl()),
  );

  sl.registerFactory<AbrirConsignacao>(
    () => AbrirConsignacao(repository: sl()),
  );
  sl.registerFactory<RecuperarConsignacoes>(
    () => RecuperarConsignacoes(repository: sl()),
  );
  sl.registerFactory<RecuperarConsignacao>(
    () => RecuperarConsignacao(repository: sl()),
  );
  sl.registerFactory<AtualizarConsignacao>(
    () => AtualizarConsignacao(repository: sl()),
  );
  sl.registerFactory<RecalcularConsignacao>(
    () => RecalcularConsignacao(repository: sl()),
  );
  sl.registerFactory<FecharConsignacao>(
    () => FecharConsignacao(repository: sl()),
  );
  sl.registerFactory<CancelarConsignacao>(
    () => CancelarConsignacao(repository: sl()),
  );

  sl.registerFactory<RecuperarEcommerces>(
    () => RecuperarEcommerces(repository: sl()),
  );
  sl.registerFactory<RecuperarEcommerce>(
    () => RecuperarEcommerce(repository: sl()),
  );
  sl.registerFactory<SalvarEcommerce>(
    () => SalvarEcommerce(repository: sl()),
  );
  sl.registerFactory<ExcluirEcommerce>(
    () => ExcluirEcommerce(repository: sl()),
  );
  sl.registerFactory<RestaurarEcommerce>(
    () => RestaurarEcommerce(repository: sl()),
  );
  sl.registerFactory<RecuperarReferenciasEcommerce>(
    () => RecuperarReferenciasEcommerce(repository: sl()),
  );
  sl.registerFactory<AdicionarReferenciaEcommerce>(
    () => AdicionarReferenciaEcommerce(repository: sl()),
  );
  sl.registerFactory<AtualizarReferenciaEcommerce>(
    () => AtualizarReferenciaEcommerce(repository: sl()),
  );
  sl.registerFactory<RecuperarProdutosDaReferenciaEcommerce>(
    () => RecuperarProdutosDaReferenciaEcommerce(repository: sl()),
  );
  sl.registerFactory<AtualizarDisponibilidadeProdutoEcommerce>(
    () => AtualizarDisponibilidadeProdutoEcommerce(repository: sl()),
  );
  sl.registerFactory<PublicarReferenciasEmLoteEcommerce>(
    () => PublicarReferenciasEmLoteEcommerce(repository: sl()),
  );
  sl.registerFactory<AtualizarDisponibilidadeProdutosEmLoteEcommerce>(
    () => AtualizarDisponibilidadeProdutosEmLoteEcommerce(repository: sl()),
  );
  sl.registerFactory<RecuperarBannersEcommerce>(
    () => RecuperarBannersEcommerce(repository: sl()),
  );
  sl.registerFactory<CriarBannerEcommerce>(
    () => CriarBannerEcommerce(repository: sl()),
  );
  sl.registerFactory<AtualizarBannerEcommerce>(
    () => AtualizarBannerEcommerce(repository: sl()),
  );
  sl.registerFactory<ExcluirBannerEcommerce>(
    () => ExcluirBannerEcommerce(repository: sl()),
  );
  sl.registerFactory<RecuperarChavesMcp>(
    () => RecuperarChavesMcp(repository: sl()),
  );
  sl.registerFactory<CriarChaveMcp>(() => CriarChaveMcp(repository: sl()));
  sl.registerFactory<RevogarChaveMcp>(
    () => RevogarChaveMcp(repository: sl()),
  );

  sl.registerFactory<CriarListaPersonalizada>(
    () => CriarListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<AdicionarItensListaPersonalizada>(
    () => AdicionarItensListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<RemoverItensListaPersonalizada>(
    () => RemoverItensListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<RecuperarListaPersonalizada>(
    () => RecuperarListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<BuscarLinkListaPersonalizada>(
    () => BuscarLinkListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<AtualizarTituloListaPersonalizada>(
    () => AtualizarTituloListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<ListarListasGrupos>(
    () => ListarListasGrupos(repository: sl()),
  );
  sl.registerFactory<RecuperarListaGrupo>(
    () => RecuperarListaGrupo(repository: sl()),
  );
  sl.registerFactory<CriarListaGrupo>(
    () => CriarListaGrupo(repository: sl()),
  );
  sl.registerFactory<AtualizarListaGrupo>(
    () => AtualizarListaGrupo(repository: sl()),
  );
  sl.registerFactory<ExcluirListaGrupo>(
    () => ExcluirListaGrupo(repository: sl()),
  );
  sl.registerFactory<DefinirListasDoGrupo>(
    () => DefinirListasDoGrupo(repository: sl()),
  );
  sl.registerFactory<EnviarIconeListaGrupo>(
    () => EnviarIconeListaGrupo(repository: sl()),
  );
  sl.registerFactory<RecuperarVitrineEcommerce>(
    () => RecuperarVitrineEcommerce(repository: sl()),
  );
  sl.registerFactory<SalvarVitrineEcommerce>(
    () => SalvarVitrineEcommerce(repository: sl()),
  );
  sl.registerFactory<RecuperarLinksEcommerce>(
    () => RecuperarLinksEcommerce(repository: sl()),
  );
  sl.registerFactory<SalvarLinksEcommerce>(
    () => SalvarLinksEcommerce(repository: sl()),
  );
  sl.registerFactory<AtualizarListaPersonalizada>(
    () => AtualizarListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<EnviarIconeListaPersonalizada>(
    () => EnviarIconeListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<AdicionarItensPorFiltroListaPersonalizada>(
    () => AdicionarItensPorFiltroListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<RecuperarPreviaListaPersonalizada>(
    () => RecuperarPreviaListaPersonalizada(repository: sl()),
  );
  sl.registerFactory<ListarListasPersonalizadas>(
    () => ListarListasPersonalizadas(repository: sl()),
  );

  sl.registerFactory<BaixarTemplateImportacaoPedidos>(
    () => BaixarTemplateImportacaoPedidos(repository: sl()),
  );
  sl.registerFactory<ImportarPedidosCsv>(
    () => ImportarPedidosCsv(repository: sl()),
  );
  sl.registerFactory<ConsultarImportacaoPedido>(
    () => ConsultarImportacaoPedido(repository: sl()),
  );

  sl.registerFactory<BaixarTemplateImportacaoVendas>(
    () => BaixarTemplateImportacaoVendas(repository: sl()),
  );
  sl.registerFactory<ImportarVendasCsv>(
    () => ImportarVendasCsv(repository: sl()),
  );
  sl.registerFactory<ConsultarImportacaoVenda>(
    () => ConsultarImportacaoVenda(repository: sl()),
  );

  sl.registerFactory<VerificarExigeClienteNaVenda>(
    () => VerificarExigeClienteNaVenda(sl()),
  );
  sl.registerFactory<RecuperarDescontoMaximoVendedor>(
    () => RecuperarDescontoMaximoVendedor(sl()),
  );
  sl.registerFactory<VerificarPermiteNotaFiscalEmail>(
    () => VerificarPermiteNotaFiscalEmail(sl()),
  );
}

void _presentation() {
  sl.registerFactory<PedidosBloc>(
    () => PedidosBloc(
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<PedidoBloc>(
    () => PedidoBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<RomaneiosBloc>(
    () => RomaneiosBloc(
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<VendasBloc>(
    () => VendasBloc(sl()),
  );

  sl.registerFactory<RomaneiosEntradaManualBloc>(
    () => RomaneiosEntradaManualBloc(sl()),
  );

  sl.registerFactory<RomaneioBloc>(
    () => RomaneioBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<RomaneioCriacaoBloc>(
    () => RomaneioCriacaoBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<VendaBloc>(
    () => VendaBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<OrcamentosBloc>(
    () => OrcamentosBloc(
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<PagamentosRealizadosBloc>(
    () => PagamentosRealizadosBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl<ApurarElegibilidade>(),
      sl<ILeitorDataDatasource>(),
      sl<RecuperarOpcoesResgatePontos>(),
    ),
  );

  sl.registerFactory<DevolucaoBloc>(
    () => DevolucaoBloc(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerFactory<ConfiguracaoFiscalBloc>(
    () => ConfiguracaoFiscalBloc(sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<DocumentosFiscaisBloc>(
    () => DocumentosFiscaisBloc(sl(), sl()),
  );
  sl.registerFactory<DocumentoFiscalDetalheBloc>(
    () => DocumentoFiscalDetalheBloc(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<RelatorioFiscalBloc>(
    () => RelatorioFiscalBloc(sl(), sl()),
  );

  sl.registerFactory<RelatorioFaturamentoBloc>(
    () => RelatorioFaturamentoBloc(sl(), sl()),
  );
  sl.registerFactory<RelatorioCurvaAbcBloc>(
    () => RelatorioCurvaAbcBloc(sl()),
  );
  sl.registerFactory<RelatorioClientesBloc>(
    () => RelatorioClientesBloc(sl()),
  );
  sl.registerFactory<RelatorioComprasClientesBloc>(
    () => RelatorioComprasClientesBloc(sl()),
  );
  sl.registerFactory<RelatorioVendasPorFuncionarioBloc>(
    () => RelatorioVendasPorFuncionarioBloc(sl()),
  );
  sl.registerFactory<RelatorioPontosFidelidadeBloc>(
    () => RelatorioPontosFidelidadeBloc(sl()),
  );
  sl.registerFactory<RelatorioClientesAniversariantesBloc>(
    () => RelatorioClientesAniversariantesBloc(sl()),
  );
  sl.registerFactory<CreditosDevolucaoBloc>(
    () => CreditosDevolucaoBloc(
        sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<TransferirCreditoBloc>(
    () => TransferirCreditoBloc(sl(), sl()),
  );
  sl.registerFactory<ComprasDoClienteBloc>(
    () => ComprasDoClienteBloc(sl()),
  );

  sl.registerFactory<ConsignacoesBloc>(
    () => ConsignacoesBloc(sl()),
  );

  sl.registerFactory<AbrirConsignacaoBloc>(
    () => AbrirConsignacaoBloc(sl(), sl(), sl()),
  );

  sl.registerFactory<ConsignacaoDetalheBloc>(
    () => ConsignacaoDetalheBloc(sl(), sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<EcommercesBloc>(
    () => EcommercesBloc(sl(), sl(), sl()),
  );

  sl.registerFactory<EcommerceConfiguracaoBloc>(
    () => EcommerceConfiguracaoBloc(sl(), sl()),
  );

  sl.registerFactory<EcommerceReferenciasBloc>(
    () => EcommerceReferenciasBloc(sl(), sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<EcommerceReferenciaDetalheBloc>(
    () => EcommerceReferenciaDetalheBloc(sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<EcommerceBannersBloc>(
    () => EcommerceBannersBloc(sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<EcommerceChavesMcpBloc>(
    () => EcommerceChavesMcpBloc(sl(), sl(), sl()),
  );

  sl.registerFactory<ListaPersonalizadaBloc>(
    () => ListaPersonalizadaBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<EcommerceVitrineBloc>(
    () => EcommerceVitrineBloc(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<EcommerceLinksCubit>(
    () => EcommerceLinksCubit(sl(), sl()),
  );
  sl.registerFactory<ListasGruposBloc>(() => ListasGruposBloc(sl(), sl()));
  sl.registerFactory<ListaGrupoBloc>(
    () => ListaGrupoBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );

  sl.registerFactory<ListasPersonalizadasBloc>(
    () => ListasPersonalizadasBloc(sl()),
  );

  sl.registerFactory<ImportarNfeEntrada>(() => ImportarNfeEntrada(sl()));
  sl.registerFactory<CriarEntradaPorContagem>(
    () => CriarEntradaPorContagem(sl()),
  );
  sl.registerFactory<ObterPedidoEntrada>(() => ObterPedidoEntrada(sl()));
  sl.registerFactory<ObterContagensEmAndamento>(
    () => ObterContagensEmAndamento(sl()),
  );
  sl.registerFactory<ObterRelatorioPedidosContagem>(
    () => ObterRelatorioPedidosContagem(sl()),
  );
  sl.registerFactory<ObterItensPedidoContagem>(
    () => ObterItensPedidoContagem(sl()),
  );
  // Singleton: guarda as categorias já carregadas.
  sl.registerLazySingleton<ListarCategoriasFiltroContagem>(
    () => ListarCategoriasFiltroContagem(sl()),
  );
  sl.registerFactory<BuscarReferenciasFiltroContagem>(
    () => BuscarReferenciasFiltroContagem(sl()),
  );
  sl.registerFactory<ListarProdutosFiltroContagem>(
    () => ListarProdutosFiltroContagem(sl()),
  );
  sl.registerFactory<RelatorioPedidosContagemCubit>(
    () => RelatorioPedidosContagemCubit(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<ObterEsperadasEntrada>(() => ObterEsperadasEntrada(sl()));
  sl.registerFactory<VincularLinhaEntrada>(() => VincularLinhaEntrada(sl()));
  sl.registerFactory<PreCadastrarLinhaEntrada>(
    () => PreCadastrarLinhaEntrada(sl()),
  );
  sl.registerFactory<IgnorarLinhaEntrada>(() => IgnorarLinhaEntrada(sl()));
  sl.registerFactory<ResolverDivergenciaEntrada>(
    () => ResolverDivergenciaEntrada(sl()),
  );
  sl.registerFactory<RegistrarContagemEntrada>(
    () => RegistrarContagemEntrada(sl()),
  );
  sl.registerFactory<RegistrarContagemLivreEntrada>(
    () => RegistrarContagemLivreEntrada(sl()),
  );
  sl.registerFactory<AssociarContagemLivreEntrada>(
    () => AssociarContagemLivreEntrada(sl()),
  );
  sl.registerFactory<DesassociarContagemLivreEntrada>(
    () => DesassociarContagemLivreEntrada(sl()),
  );
  sl.registerFactory<CorrigirContagemEntrada>(
    () => CorrigirContagemEntrada(sl()),
  );
  sl.registerFactory<DecidirDivergenciaEntrada>(
    () => DecidirDivergenciaEntrada(sl()),
  );
  sl.registerFactory<RegistrarEtiquetasEntrada>(
    () => RegistrarEtiquetasEntrada(sl()),
  );
  sl.registerFactory<RegistrarLeiturasEntrada>(
    () => RegistrarLeiturasEntrada(sl()),
  );
  sl.registerFactory<FaturarEntrada>(() => FaturarEntrada(sl(), sl()));
  // Singletons: o cache de leitura vive no use case (e o Criar* o atualiza).
  sl.registerLazySingleton<RecuperarCoresDeProdutos>(
    () => RecuperarCoresDeProdutos(sl()),
  );
  sl.registerLazySingleton<RecuperarEstampasDeProdutos>(
    () => RecuperarEstampasDeProdutos(sl()),
  );
  sl.registerLazySingleton<RecuperarTamanhosDeProdutos>(
    () => RecuperarTamanhosDeProdutos(sl()),
  );
  sl.registerFactory<CriarCorDeProdutos>(() => CriarCorDeProdutos(sl(), sl()));
  sl.registerFactory<CriarEstampaDeProdutos>(
    () => CriarEstampaDeProdutos(sl(), sl()),
  );
  sl.registerFactory<VariacoesProdutoBloc>(
    () => VariacoesProdutoBloc(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<PedidoEntradaBloc>(
    () => PedidoEntradaBloc(
      sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), //
      sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(),
    ),
  );

  sl.registerFactory<ImportarPedidosCsvBloc>(
    () => ImportarPedidosCsvBloc(sl(), sl(), sl()),
  );

  sl.registerFactory<ImportarVendasCsvBloc>(
    () => ImportarVendasCsvBloc(sl(), sl(), sl()),
  );
}
