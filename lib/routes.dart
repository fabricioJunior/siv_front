import 'package:autenticacao/pages.dart' hide SelecionarEmpresaPage;
import 'package:autenticacao/models.dart' show TerminalDoUsuario;
import 'package:autenticacao/domain/models/licenciado.dart';
import 'package:autenticacao/domain/usecases/recuperar_usuarios.dart';
import 'package:comercial/models.dart' show Consignacao;
import 'package:comercial/pages.dart';
import 'package:comercial/presentation/blocs/ecommerce_chaves_mcp_bloc/ecommerce_chaves_mcp_bloc.dart' show EcommerceChavesMcpBloc;
import 'package:comercial/use_cases.dart'
    show BuscarResumoCreditoDevolucao, GetComprasDoCliente;
import 'package:comercial/presentation/widgets/lista_seletores.dart';
import 'package:comercial/presentation/widgets/ultima_compra_cliente_info.dart';
import 'package:comercial/presentation/widgets/transferir_credito_dialogo.dart';
import 'package:comercial/presentation/widgets/cliente_compras_aba.dart';
import 'package:comercial/presentation/widgets/cliente_credito_aba.dart';
import 'package:comunicados/presentation.dart';
import 'package:core/produtos_compartilhados.dart' show OrigemCompartilhadaTipo;
import 'package:entregas/pages.dart';
import 'package:core/seletores.dart' show SelectData;
import 'package:empresas/presentation.dart';
import 'package:empresas/use_cases.dart' show RecuperarTerminais;
import 'package:estoque/domain/models/preco_referencia_estoque.dart';
import 'package:estoque/presentation.dart';
import 'package:importacao/presentation.dart';
import 'package:siv_front/presentation/acesso_importacao.dart';
import 'package:core/injecoes.dart';
import 'package:core/permissoes/componente_controlado_wiget.dart';
import 'package:core/sessao.dart';
import 'package:siv_front/presentation/bloc/app_bloc/app_bloc.dart';
import 'package:financeiro/pages.dart';
import 'package:financeiro/presentation.dart' show FormasDePagamentoGrade;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pessoas/models.dart' show TipoFuncionario;
import 'package:pessoas/pages.dart';
import 'package:pagamentos/pages.dart';
import 'package:pagamentos/use_cases.dart'
    show RecuperarProvidersPagamentosAvulsos;
import 'package:precos/presentation.dart';
import 'package:precos/use_cases.dart' show RecuperarPrecosDasReferencias;
import 'package:promocoes/pages.dart';
import 'package:promocoes/presentation.dart' show PromocaoSeletor;
import 'package:produtos/data/remote/dtos/cor_dto.dart';
import 'package:produtos/data/remote/dtos/tamanho_dto.dart';
import 'package:produtos/presentation.dart';
import 'package:produtos/use_cases.dart'
    show
        BuscarReferencias,
        RecuperarReferencias;
import 'package:sistema/pages.dart';
import 'package:siv_front/presentation/pages/selecionar_terminal_page.dart';
import 'package:siv_front/presentation/pages/home_page.dart';
import 'package:siv_front/presentation/pages/selecionar_empresa_page.dart';
import 'package:siv_front/presentation/pages/splash_page.dart';
import 'package:siv_front/presentation/pages/sync_page.dart';
import 'package:core/impressora.dart';

Map<String, Widget Function(BuildContext)> routes = {
  '/': (context) => const SplashPage(),
  '/home': (context) => const HomePage(),
  '/sincronizacao': (context) => const SyncPage(),
  '/impressao_progress': (context) => ImpressaoProgressPage(
    itens: args(context)['itens'],
    quantidadeDeVias: args(context)['quantidadeDeVias'] ?? 1,
  ),
  ////AUTENTICACAO:
  '/login': (context) =>
      LoginPage(trocandoDeEmpresa: args(context)['trocandoDeEmpresa'] ?? false),
  '/usuarios': (context) => const UsuariosPage(),
  '/usuario': (context) {
    return UsuarioPage(idUsuario: args(context)['idUsuario']);
  },
  '/grupos_de_acesso': (context) {
    return const GruposDeAcessoPage();
  },
  '/grupo_de_acesso': (context) {
    return GrupoDeAcessoPage(idGrupoDeAcesso: args(context)['idGrupoDeAcesso']);
  },
  '/vinculos_grupo_de_acesso_com_usuario': (context) {
    return VinculosGrupoDeAcessoComUsuarioPage(
      idUsuario: args(context)['idUsuario'],
    );
  },
  '/vinculos_terminais_com_usuario': (context) {
    return TerminaisDoUsuarioPage(idUsuario: args(context)['idUsuario']);
  },
  '/selecionar_empresa': (context) {
    return const SelecionarEmpresaPage();
  },
  '/selecionar_licenciado': (context) {
    final raw = args(context)['licenciados'];
    final licenciados = raw is List<Licenciado> ? raw : const <Licenciado>[];
    return SelecionarLicenciadoPage(licenciados: licenciados);
  },
  '/selecionar_terminal': (context) {
    final terminaisArg = args(context)['terminais'];
    final terminais = terminaisArg is List<TerminalDoUsuario>
        ? terminaisArg
        : const <TerminalDoUsuario>[];

    return SelecionarTerminalPage(terminais: terminais);
  },

  ///EMPRESAS:
  '/empresas': (context) {
    return const EmpresasPage();
  },
  '/empresa': (context) {
    return EmpresaPage(idEmpresa: args(context)['idEmpresa']);
  },
  '/terminais': (context) {
    final empresaIdArg = args(context)['empresaId'];
    final empresaId = empresaIdArg is int
        ? empresaIdArg
        : int.tryParse(empresaIdArg?.toString() ?? '') ?? 0;
    return TerminaisPage(empresaId: empresaId);
  },

  ///PESSOAS:
  '/pessoas': (context) {
    return _rotaProtegida(route: '/pessoas', child: const PessoasPage());
  },
  '/pessoa': (context) {
    return PessoaPage(
      idPessoa: args(context)['idPessoa'],
      modo: ['completo', PessoaFormularioModo.completo].contains(args(context)['modo'])
          ? PessoaFormularioModo.completo
          : PessoaFormularioModo.cliente,
    );
  },
  '/pessoa_visualizacao': (context) =>
      _clientePage(context, ClienteAba.de(args(context)['aba'])),
  '/pontos_page': (context) => _clientePage(context, ClienteAba.pontos),
  '/enderecos_page': (context) => _clientePage(context, ClienteAba.enderecos),
  '/selecionar_endereco': (context) {
    return SelecionarEnderecoPage(
      idPessoa: args(context)['idPessoa'],
      titulo: args(context)['titulo'],
    );
  },
  '/selecionar_pessoa': (context) {
    final retorno = args(context)['retornarSomenteId'];
    final retornarSomenteId = retorno == true || retorno == 'true';
    return SelecionarPessoaPage(retornarSomenteId: retornarSomenteId);
  },

  ///PAGAMENTOS:
  '/pagamentos_avulsos': (context) {
    return _rotaProtegida(
      route: '/pagamentos_avulsos',
      child: const PagamentosAvulsosPage(),
    );
  },
  '/pagamento_avulso': (context) {
    return _rotaProtegida(
      route: '/pagamento_avulso',
      child: PagamentoAvulsoPage(
        retornarAoSalvar: args(context)['retornarAoSalvar'] == true,
      ),
    );
  },
  '/formas_de_pagamento': (context) {
    return _rotaProtegida(
      route: '/formas_de_pagamento',
      child: FormasDePagamentoPage(),
    );
  },
  '/forma_de_pagamento': (context) {
    return FormaDePagamentoPage(
      idFormaDePagamento: args(context)['idFormaDePagamento'],
      obterProviders: () => sl<RecuperarProvidersPagamentosAvulsos>().call(),
    );
  },
  '/fluxo_de_caixa': (context) {
    final sessao = sl<IAcessoGlobalSessao>();
    final empresaIdArg = args(context)['empresaId'];
    final terminalIdArg = args(context)['terminalId'];

    final empresaId = empresaIdArg is int
        ? empresaIdArg
        : int.tryParse(empresaIdArg?.toString() ?? '');
    final terminalId = terminalIdArg is int
        ? terminalIdArg
        : int.tryParse(terminalIdArg?.toString() ?? '');

    return _rotaProtegida(
      route: '/fluxo_de_caixa',
      child: FluxoDeCaixaPage(
        empresaId: empresaId ?? sessao.empresaIdDaSessao,
        terminalId: terminalId ?? sessao.terminalIdDaSessao,
      ),
    );
  },
  '/suprimentos': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/suprimentos',
        child: SuprimentosPage(caixaId: caixaId),
      ),
    );
  },
  '/suprimento': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/suprimento',
        child: SuprimentoPage(caixaId: caixaId),
      ),
    );
  },
  '/sangrias': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/sangrias',
        child: SangriasPage(caixaId: caixaId),
      ),
    );
  },
  '/sangria': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/sangria',
        child: SangriaPage(caixaId: caixaId),
      ),
    );
  },
  '/despesas_do_caixa': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/despesas_do_caixa',
        child: DespesasDoCaixaPage(caixaId: caixaId),
      ),
    );
  },
  '/despesa_do_caixa': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/despesa_do_caixa',
        child: DespesaDoCaixaPage(caixaId: caixaId),
      ),
    );
  },
  '/contagem_do_caixa': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/contagem_do_caixa',
        child: ContagemDoCaixaPage(caixaId: caixaId),
      ),
    );
  },
  '/recibo_fechamento_caixa': (context) {
    final caixaIdArg = args(context)['caixaId'];
    final caixaId = caixaIdArg is int
        ? caixaIdArg
        : int.tryParse(caixaIdArg?.toString() ?? '') ?? 0;

    return _rotaProtegida(
      route: '/recibo_fechamento_caixa',
      child: ReciboFechamentoCaixaPage(caixaId: caixaId),
    );
  },

  ///DESPESAS:
  '/categoria_despesa': (context) {
    return _rotaProtegida(
      route: '/categoria_despesa',
      child: CategoriaDespesaPage(id: args(context)['id']),
    );
  },
  '/origem_pagamento_despesa': (context) {
    return _rotaProtegida(
      route: '/origem_pagamento_despesa',
      child: OrigemPagamentoDespesaPage(id: args(context)['id']),
    );
  },
  '/lancar_despesa': (context) {
    return _rotaProtegida(
      route: '/lancar_despesa',
      child: LancarDespesaPage(
        caixaId: args(context)['caixaId'],
        dataInicial: args(context)['dataPagamento'],
      ),
    );
  },
  '/controle_despesas': (context) {
    return _rotaProtegida(
      route: '/controle_despesas',
      child: const ControleDeDespesasPage(),
    );
  },
  '/historico_de_caixas': (context) {
    return _rotaProtegida(
      route: '/historico_de_caixas',
      child: HistoricoDeCaixasPage(
        obterTerminais: () async {
          final empresaId = sl<IAcessoGlobalSessao>().empresaIdDaSessao;
          if (empresaId == null) return const [];
          final terminais = await sl<RecuperarTerminais>().call(
            empresaId: empresaId,
          );
          return terminais
              .where((t) => t.id != null)
              .map((t) => SelectData(id: t.id!, nome: t.nome, data: const {}))
              .toList();
        },
        obterUsuarios: () async {
          final usuarios = await sl<RecuperarUsuarios>().call();
          return usuarios
              .map((u) => SelectData(id: u.id, nome: u.nome, data: const {}))
              .toList();
        },
      ),
    );
  },
  // Telas-hub (ex-agregadoras) não são mais destino de rota -- a lista de
  // filhas virou acordeão no menu lateral (ver AppShell). Rotas antigas
  // continuam existindo só pra não quebrar deep-link externo: redirecionam
  // pra primeira filha, na mesma ordem do acordeão correspondente.
  '/administracao': (context) {
    return _rotaProtegida(
      route: '/administracao',
      child: const _RedirecionarRota(destino: '/usuarios'),
    );
  },
  '/relatorios': (context) {
    return _rotaProtegida(
      route: '/relatorios',
      child: const _RedirecionarRota(destino: '/relatorio_faturamento'),
    );
  },

  ///COMERCIAL:
  '/comercial': (context) {
    return _rotaProtegida(
      route: '/comercial',
      child: const _RedirecionarRota(destino: '/venda'),
    );
  },
  '/venda': (context) {
    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/venda',
        child: VendaPage(
          pessoaSeletor: (data) => SeletorPessoa(
            titulo: 'Cliente',
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            retornarSomenteId: false,
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            clienteOuFuncionario: true,
            compacto: data.compacto,
            construirInfoExtra: (pessoa) =>
                UltimaCompraClienteInfo(pessoa: pessoa),
          ),
          vendedoresSeletor: (data) => FuncionarioSeletor(
            modo: FuncionarioSeletorModo.unica,
            tipoFuncionario: TipoFuncionario.vendedor,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            titulo: 'Vendedor',
            compacto: data.compacto,
          ),
          tabelasDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            titulo: 'Tabela de preço',
            modo: TabelasDePrecoSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            compacto: data.compacto,
          ),
          formaPagamentoGrade: (data) => FormasDePagamentoGrade(data: data),
        ),
      ),
    );
  },
  '/orcamentos': (context) {
    return _rotaProtegida(route: '/orcamentos', child: const OrcamentosPage());
  },
  '/devolucao': (context) {
    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(route: '/devolucao', child: const DevolucaoPage()),
    );
  },
  '/credito_devolucao_movimentacoes': (context) {
    return _rotaProtegida(
      route: '/credito_devolucao_movimentacoes',
      child: _clientePage(
        context,
        ClienteAba.credito,
        idPessoa: args(context)['pessoaId'],
      ),
    );
  },
  '/documentos_fiscais': (context) {
    return _rotaProtegida(
      route: '/documentos_fiscais',
      child: const DocumentosFiscaisPage(),
    );
  },
  '/documento_fiscal': (context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    return _rotaProtegida(
      route: '/documento_fiscal',
      child: DocumentoFiscalPage(documentoId: args['id'] as int),
    );
  },
  '/relatorio_fiscal': (context) {
    return _rotaProtegida(
      route: '/relatorio_fiscal',
      child: const RelatorioFiscalPage(),
    );
  },
  '/configuracao_fiscal': (context) {
    final empresaIdArg = args(context)['empresaId'];
    final empresaId = empresaIdArg is int
        ? empresaIdArg
        : int.tryParse(empresaIdArg?.toString() ?? '');
    return _rotaProtegida(
      route: '/configuracao_fiscal',
      child: ConfiguracaoFiscalPage(empresaId: empresaId),
    );
  },
  '/configuracao_entrega': (context) {
    return _rotaProtegida(
      route: '/configuracao_entrega',
      child: const ConfiguracaoEntregaPage(),
    );
  },
  '/configuracao_frete': (context) {
    return _rotaProtegida(
      route: '/configuracao_frete',
      child: const ConfiguracaoFretePage(),
    );
  },
  '/configuracao_frete_gratis': (context) {
    return _rotaProtegida(
      route: '/configuracao_frete_gratis',
      child: const ConfiguracaoFreteGratisPage(),
    );
  },
  '/configuracao_frete_motoboy': (context) {
    return _rotaProtegida(
      route: '/configuracao_frete_motoboy',
      child: const ConfiguracaoFreteMotoboyPage(),
    );
  },
  '/ecommerces': (context) {
    return _rotaProtegida(
      route: '/ecommerces',
      child: EcommercesPage(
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
    );
  },
  '/configuracao_ecommerce': (context) {
    final routeArgs = args(context);
    final empresaIdArg = routeArgs['empresaId'];
    final empresaId = empresaIdArg is int
        ? empresaIdArg
        : int.tryParse(empresaIdArg?.toString() ?? '');
    final ecommerceIdArg = routeArgs['ecommerceId'];
    final ecommerceId = ecommerceIdArg is int
        ? ecommerceIdArg
        : int.tryParse(ecommerceIdArg?.toString() ?? '');
    return _rotaProtegida(
      route: '/configuracao_ecommerce',
      child: EcommerceConfiguracaoPage(
        empresaId: empresaId,
        ecommerceId: ecommerceId,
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
    );
  },
  '/listas_personalizadas': (context) {
    return _rotaProtegida(
      route: '/listas_personalizadas',
      child: const ListasPersonalizadasPage(),
    );
  },
  '/lista_personalizada': (context) {
    final routeArgs = args(context);
    final idArg = routeArgs['id'];
    return _rotaProtegida(
      route: '/listas_personalizadas',
      child: ListaPersonalizadaPage(
        listaId: idArg is int ? idArg : int.tryParse(idArg?.toString() ?? ''),
        seletores: _listaSeletores(),
      ),
    );
  },
  '/listas_grupos': (context) {
    return _rotaProtegida(
      route: '/listas_grupos',
      child: const ListasPersonalizadasPage(abaInicial: ListasAba.grupos),
    );
  },
  '/lista_grupo': (context) {
    final idArg = args(context)['id'];
    return _rotaProtegida(
      route: '/listas_grupos',
      child: ListaGrupoPage(
        grupoId: idArg is int ? idArg : int.tryParse(idArg?.toString() ?? ''),
      ),
    );
  },
  '/ecommerce_vitrine': (context) {
    return _rotaProtegida(
      route: '/ecommerce_vitrine',
      child: ListasPersonalizadasPage(
        abaInicial: ListasAba.vitrine,
        ecommerceIdInicial: args(context)['ecommerceId'] as int?,
      ),
    );
  },
  '/ecommerce_referencias': (context) {
    final routeArgs = args(context);
    final ecommerceId = routeArgs['ecommerceId'];
    return _rotaProtegida(
      route: '/ecommerce_referencias',
      // Sem canal (menu, recarregar a página, URL direta) não há o que listar: cai na vitrine,
      // onde o canal é escolhido.
      child: ecommerceId is int
          ? EcommerceReferenciasPage(ecommerceId: ecommerceId, tituloCanal: routeArgs['titulo'] as String?)
          : const ListasPersonalizadasPage(abaInicial: ListasAba.vitrine),
    );
  },
  '/ecommerce_agente_ia': (context) {
    final routeArgs = args(context);
    return _rotaProtegida(
      route: '/ecommerce_agente_ia',
      child: EcommerceAgenteIaPage(
        ecommerceId: routeArgs['ecommerceId'] as int,
        tituloCanal: routeArgs['titulo'] as String?,
        urlMcp: '${sl<ApiBaseUrlConfig>().urlBase}/v1/mcp/vendas',
        temPermissao: PermissaoPorNome.acessoPermitido('MCPFM001'),
        criarBloc: () => sl<EcommerceChavesMcpBloc>(),
      ),
    );
  },
  '/ecommerce_pedidos': (context) {
    return _rotaProtegida(
      route: '/ecommerce_pedidos',
      child: const PedidosPage(apenasOrigemEcommerce: true),
    );
  },
  '/ecommerce_promocoes': (context) {
    return _rotaProtegida(
      route: '/ecommerce_promocoes',
      child: PromocoesPage(apenasCanalEcommerce: true),
    );
  },
  '/chamar_entregador': (context) {
    return _rotaProtegida(
      route: '/chamar_entregador',
      child: const ChamarEntregadorPage(),
    );
  },
  '/relatorio_faturamento': (context) {
    return _rotaProtegida(
      route: '/relatorio_faturamento',
      child: const RelatorioFaturamentoPage(),
    );
  },
  '/relatorio_curva_abc': (context) {
    return _rotaProtegida(
      route: '/relatorio_curva_abc',
      child: const RelatorioCurvaAbcPage(),
    );
  },
  '/relatorio_clientes_ativos': (context) {
    return _rotaProtegida(
      route: '/relatorio_clientes_ativos',
      child: const RelatorioClientesAtivosPage(),
    );
  },
  '/relatorio_frequencia_clientes': (context) {
    return _rotaProtegida(
      route: '/relatorio_frequencia_clientes',
      child: const RelatorioFrequenciaClientesPage(),
    );
  },
  '/relatorio_estoque': (context) {
    return _rotaProtegida(
      route: '/relatorio_estoque',
      child: const RelatorioEstoquePage(),
    );
  },
  '/relatorio_movimentacoes': (context) {
    return _rotaProtegida(
      route: '/relatorio_movimentacoes',
      child: const RelatorioMovimentacoesPage(),
    );
  },
  '/relatorio_pedidos_contagem': (context) {
    return _rotaProtegida(
      route: '/relatorio_pedidos_contagem',
      child: RelatorioPedidosContagemPage(
        fornecedorSeletor: (data) => SeletorPessoa(
          titulo: 'Fornecedor',
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          retornarSomenteId: false,
          onChanged: data.onChanged,
          eFornecedor: true,
          compacto: data.compacto,
        ),
        tabelaPrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          titulo: 'Tabela do pedido',
          compacto: data.compacto,
        ),
      ),
    );
  },
  '/relatorio_compras_clientes': (context) {
    return _rotaProtegida(
      route: '/relatorio_compras_clientes',
      child: const RelatorioComprasClientesPage(),
    );
  },
  '/relatorio_clientes_aniversariantes': (context) {
    return _rotaProtegida(
      route: '/relatorio_clientes_aniversariantes',
      child: const RelatorioClientesAniversariantesPage(),
    );
  },
  '/cliente_compras': (context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    return _rotaProtegida(
      route: '/cliente_compras',
      child: ComprasDoClientePage(
        pessoaId: args['pessoaId'] as int,
        nomeCliente: args['nome'] as String,
      ),
    );
  },
  '/relatorio_produtos_defasados': (context) {
    return _rotaProtegida(
      route: '/relatorio_produtos_defasados',
      child: const RelatorioProdutosDefasadosPage(),
    );
  },
  '/relatorio_giro_estoque': (context) {
    return _rotaProtegida(
      route: '/relatorio_giro_estoque',
      child: RelatorioGiroEstoquePage(
        seletorCategorias: (data) => CategoriaSeletor(
          modo: CategoriaSeletorModo.multipla,
          idCategoriasSelecionadasIniciais:
              (data.itemsSelecionadosInicial ?? []).map((s) => s.id).toList(),
          onChanged: data.onChanged,
        ),
        seletorFornecedores: (data) => SeletorPessoa(
          modo: PessoaSeletorModo.multipla,
          titulo: 'Fornecedores',
          eFornecedor: true,
          retornarSomenteId: false,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
        ),
        seletorMarcas: (data) => MarcaSeletor(
          idMarcasSelecionadasIniciais:
              (data.itemsSelecionadosInicial ?? []).map((s) => s.id).toList(),
          onChanged: data.onChanged,
        ),
        seletorTamanhos: (data) => TamanhoSeletor(
          modo: TamanhoSeletorModo.multipla,
          tamanhosSelecionadosIniciais: (data.itemsSelecionadosInicial ?? [])
              .map((s) => TamanhoDto(id: s.id, nome: s.nome, inativo: false))
              .toList(),
          onChanged: data.onChanged,
        ),
        seletorCores: (data) => CorSeletor(
          modo: CorSeletorModo.multipla,
          coresSelecionadasIniciais: (data.itemsSelecionadosInicial ?? [])
              .map((s) => CorDto(id: s.id, nome: s.nome, inativo: false))
              .toList(),
          onChanged: data.onChanged,
        ),
      ),
    );
  },
  '/relatorio_pontos_fidelidade': (context) {
    return _rotaProtegida(
      route: '/relatorio_pontos_fidelidade',
      child: const RelatorioPontosFidelidadePage(),
    );
  },
  '/relatorio_vendas_por_funcionario': (context) {
    return _rotaProtegida(
      route: '/relatorio_vendas_por_funcionario',
      child: RelatorioVendasPorFuncionarioPage(
        funcionariosSeletor: (data) => FuncionarioSeletor(
          modo: FuncionarioSeletorModo.multipla,
          onChanged: data.onChanged,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
        ),
      ),
    );
  },
  '/pedidos': (context) {
    return _rotaProtegida(route: '/pedidos', child: const PedidosPage());
  },
  '/importar_pedidos_csv': (context) {
    return _rotaProtegida(
      route: '/importar_pedidos_csv',
      child: ImportarPedidosCsvPage(
        tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          titulo: 'Tabela de preço',
        ),
      ),
    );
  },
  '/importacao_guiada': (context) {
    return _rotaProtegida(
      route: '/importacao_guiada',
      child: _SomenteQuemImporta(
        child: ImportacaoGuiadaPage(
          tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            modo: TabelasDePrecoSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            onChanged: data.onChanged,
            titulo: 'Tabela de preço',
          ),
          funcionarioSeletor: (data) => FuncionarioSeletor(
            modo: FuncionarioSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
            onChanged: data.onChanged,
            titulo: 'Funcionário',
          ),
        ),
      ),
    );
  },
  '/importar_nfe': (context) {
    return _rotaProtegida(
      route: '/importar_nfe',
      child: ImportarNfePage(
        tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          titulo: 'Tabela de preço',
        ),
      ),
    );
  },
  '/entrada_contagem': (context) {
    return _rotaProtegida(
      route: '/entrada_contagem',
      child: const ContagensEmAndamentoPage(),
    );
  },
  '/entrada_contagem/nova': (context) {
    return _rotaProtegida(
      route: '/entrada_contagem/nova',
      child: EntradaPorContagemPage(
        fornecedorSeletor: (data) => SeletorPessoa(
          titulo: 'Fornecedor',
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          retornarSomenteId: false,
          onChanged: data.onChanged,
          eFornecedor: true,
          compacto: data.compacto,
        ),
        tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          titulo: 'Tabela de preço',
        ),
        funcionarioSeletor: (data) => FuncionarioSeletor(
          modo: FuncionarioSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
          onChanged: data.onChanged,
          titulo: 'Funcionário responsável',
        ),
      ),
    );
  },
  '/pedido_entrada': (context) {
    // Recarregar a página (F5, Safari descartando a aba) mantém a URL mas
    // perde os argumentos: sem pedidoId volta para a lista de contagens.
    if (args(context)['pedidoId'] == null) {
      return _rotaProtegida(
        route: '/entrada_contagem',
        child: const ContagensEmAndamentoPage(),
      );
    }
    return _rotaProtegida(
      route: '/pedido_entrada',
      child: PedidoEntradaPage(
        pedidoId: args(context)['pedidoId'],
        categoriaSeletor: (data) => CategoriaSeletor(
          modo: CategoriaSeletorModo.unica,
          compacto: data.compacto,
          onChanged: data.onChanged,
        ),
        referenciaSeletor: (data) => ReferenciaSeletor(
          modo: ReferenciaSeletorModo.unica,
          compacto: data.compacto,
          permitirCadastro: false,
          onChanged: data.onChanged,
        ),
        referenciaContagemSeletor: (data) => ReferenciaSeletor(
          modo: ReferenciaSeletorModo.unica,
          compacto: data.compacto,
          onChanged: data.onChanged,
        ),
        corSeletor: (data) => CorSeletor(
          modo: CorSeletorModo.multipla,
          compacto: data.compacto,
          onChanged: data.onChanged,
        ),
        tamanhoSeletor: (data) => TamanhoSeletor(
          modo: TamanhoSeletorModo.multipla,
          compacto: data.compacto,
          onChanged: data.onChanged,
        ),
        estampaSeletor: (data) => EstampaSeletor(
          modo: EstampaSeletorModo.multipla,
          compacto: data.compacto,
          onChanged: data.onChanged,
          titulo: 'Estampas (opcional)',
        ),
        // Uma página de 50 no servidor (não baixa o cadastro inteiro a cada
        // letra digitada).
        buscarReferenciasParecidas: (nome) async =>
            (await sl<BuscarReferencias>().call(
              busca: nome.isEmpty ? null : nome,
            ))
                .items
                .map((i) => i.referencia)
                .where((r) => r.id != null)
                .map((r) => ReferenciaParecida(id: r.id!, nome: r.nome))
                .toList(),
      ),
    );
  },
  '/pedido': (context) {
    return PedidoPage(
      idPedido: args(context)['idPedido'],
      pessoaSeletor: (data) => SeletorPessoa(
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        retornarSomenteId: false,
        onChanged: data.onChanged,
        onlyView: data.onlyView,
      ),
      funcionarioSeletor: (data) => FuncionarioSeletor(
        modo: FuncionarioSeletorModo.unica,
        itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
        onChanged: data.onChanged,
        onlyView: data.onlyView,
        titulo: 'Funcionário',
      ),
      tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
        modo: TabelasDePrecoSeletorModo.unica,
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        onChanged: data.onChanged,
        onlyView: data.onlyView,
        titulo: 'Tabela de preço',
      ),
      formaPagamentoGrade: (data) => FormasDePagamentoGrade(data: data),
    );
  },
  '/romaneios': (context) {
    return _rotaProtegida(route: '/romaneios', child: const RomaneiosPage());
  },
  '/vendas': (context) {
    return _rotaProtegida(
      route: '/vendas',
      child: VendasPage(
        funcionariosSeletor: (data) => FuncionarioSeletor(
          modo: FuncionarioSeletorModo.multipla,
          onChanged: data.onChanged,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
        ),
      ),
    );
  },
  '/romaneios_entrada_manual': (context) {
    return _rotaProtegida(
      route: '/romaneios_entrada_manual',
      child: const RomaneiosEntradaManualPage(),
    );
  },
  '/romaneio': (context) {
    return RomaneioPage(
      idRomaneio: args(context)['idRomaneio'],
      permitirEdicao: args(context)['permitirEdicao'] ?? true,
      funcionarioSeletor: (data) => FuncionarioSeletor(
        modo: FuncionarioSeletorModo.unica,
        itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
        onChanged: data.onChanged,
        onlyView: data.onlyView,
      ),
      tableDePrecoSeletor: (data) => TabelasDePrecoSeletor(
        modo: TabelasDePrecoSeletorModo.unica,
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        onlyView: data.onlyView,
      ),
      pessoaSeletor: (data) => SeletorPessoa(
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        retornarSomenteId: false,
        onChanged: data.onChanged,
        onlyView: data.onlyView,
      ),
      formaPagamentoGrade: (data) => FormasDePagamentoGrade(data: data),
    );
  },
  '/cancelar_romaneio': (context) {
    final idRomaneioArg = args(context)['idRomaneio'];
    final idRomaneio = idRomaneioArg is int
        ? idRomaneioArg
        : int.tryParse(idRomaneioArg?.toString() ?? '');

    return _rotaProtegida(
      route: '/cancelar_romaneio',
      child: CancelamentoRomaneioPage(idRomaneio: idRomaneio),
    );
  },

  '/criar_romaneio_por_parametros': (context) {
    final argumentos = args(context);
    final hashLista =
        (argumentos['listaCompartilhadaHash'] ?? argumentos['hashLista'])
            ?.toString() ??
        '';
    final descontoArg = argumentos['desconto'];
    final desconto = descontoArg is num
        ? descontoArg.toDouble()
        : double.tryParse(descontoArg?.toString() ?? '') ?? 0;
    final formasDePagamentoRaw =
        argumentos['formasDePagamentoRealizadas'] as List<dynamic>? ?? const [];
    final formasDePagamentoRealizadas = formasDePagamentoRaw
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final descontosItensRaw =
        argumentos['descontosItens'] as List<dynamic>? ?? const [];
    final descontosItens = descontosItensRaw
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final descontosPromocaoRaw =
        argumentos['descontosPromocao'] as List<dynamic>? ?? const [];
    final descontosPromocao = descontosPromocaoRaw
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final cuponsRaw = argumentos['cupons'] as List<dynamic>? ?? const [];
    final cupons = cuponsRaw
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final valorTaxaEntregaArg = argumentos['valorTaxaEntrega'];
    final valorTaxaEntrega = valorTaxaEntregaArg is num
        ? valorTaxaEntregaArg.toDouble()
        : double.tryParse(valorTaxaEntregaArg?.toString() ?? '') ?? 0;
    final incluirCpfNaNota = argumentos['incluirCpfNaNota'] as bool? ?? true;
    final cpfNaNota = argumentos['cpfNaNota']?.toString() ?? '';
    final pontuarFidelidade = argumentos['pontuarFidelidade'] as bool? ?? false;
    final resgatePontos = argumentos['resgatePontos'] as Map<String, dynamic>?;
    final enviarNotaPorEmail =
        argumentos['enviarNotaPorEmail'] as bool? ?? false;
    final emailNota = argumentos['emailNota']?.toString() ?? '';
    final consignacaoIdArg = argumentos['consignacaoId'];
    final consignacaoId = consignacaoIdArg is int
        ? consignacaoIdArg
        : int.tryParse(consignacaoIdArg?.toString() ?? '');
    final romaneiosConsignacaoRaw =
        argumentos['romaneiosConsignacao'] as List<dynamic>? ?? const [];
    final romaneiosConsignacao = romaneiosConsignacaoRaw
        .map((item) => item is int ? item : int.tryParse(item.toString()))
        .whereType<int>()
        .toList(growable: false);

    return _rotaProtegidaPorCaixaAberto(
      child: CriarRomaneioPorParametrosPage(
        hashLista: hashLista,
        formasDePagamentoRealizadas: formasDePagamentoRealizadas,
        desconto: desconto,
        descontosItens: descontosItens,
        descontosPromocao: descontosPromocao,
        cupons: cupons.isEmpty ? null : cupons,
        valorTaxaEntrega: valorTaxaEntrega,
        incluirCpfNaNota: incluirCpfNaNota,
        cpfNaNota: cpfNaNota,
        pontuarFidelidade: pontuarFidelidade,
        resgatePontos: resgatePontos,
        enviarNotaPorEmail: enviarNotaPorEmail,
        emailNota: emailNota,
        consignacaoId: consignacaoId,
        romaneiosConsignacao: romaneiosConsignacao,
      ),
    );
  },

  ///CONSIGNACAO:
  '/consignacoes': (context) {
    return _rotaProtegida(
      route: '/consignacoes',
      child: const ConsignacoesPage(),
    );
  },
  '/consignacao_abrir': (context) {
    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/consignacao_abrir',
        child: AbrirConsignacaoPage(
          pessoaSeletor: (data) => SeletorPessoa(
            titulo: 'Cliente',
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            retornarSomenteId: false,
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            eCliente: true,
          ),
          funcionarioSeletor: (data) => FuncionarioSeletor(
            modo: FuncionarioSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            titulo: 'Vendedor',
          ),
          tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            titulo: 'Tabela de preço',
            modo: TabelasDePrecoSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            onChanged: data.onChanged,
            onlyView: data.onlyView,
          ),
        ),
      ),
    );
  },
  '/consignacao_bipagem': (context) {
    final argumentos = args(context);
    final consignacaoIdArg = argumentos['consignacaoId'];
    final consignacaoId = consignacaoIdArg is int
        ? consignacaoIdArg
        : int.tryParse(consignacaoIdArg?.toString() ?? '') ?? 0;
    final origemNome = argumentos['origem']?.toString();
    final origem = OrigemCompartilhadaTipo.values.firstWhere(
      (valor) => valor.name == origemNome,
      orElse: () => OrigemCompartilhadaTipo.consignacaoSaida,
    );
    final romaneiosConsignacaoRaw =
        argumentos['romaneiosConsignacao'] as List<dynamic>? ?? const [];
    final romaneiosConsignacao = romaneiosConsignacaoRaw
        .map((item) => item is int ? item : int.tryParse(item.toString()))
        .whereType<int>()
        .toList(growable: false);

    return _rotaProtegida(
      route: '/consignacao_bipagem',
      child: ConsignacaoBipagemPage(
        consignacaoId: consignacaoId,
        pessoaId: argumentos['pessoaId'],
        funcionarioId: argumentos['funcionarioId'],
        tabelaPrecoId: argumentos['tabelaPrecoId'],
        origem: origem,
        romaneiosConsignacao: romaneiosConsignacao,
      ),
    );
  },
  '/consignacao': (context) {
    final argumentos = args(context);
    final idArg = argumentos['id'];
    final id = idArg is int
        ? idArg
        : int.tryParse(idArg?.toString() ?? '') ?? 0;

    return _rotaProtegida(
      route: '/consignacao',
      child: ConsignacaoDetalhePage(id: id),
    );
  },
  '/consignacao_acerto': (context) {
    final argumentos = args(context);
    final consignacao = argumentos['consignacao'] as Consignacao;

    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/consignacao_acerto',
        child: ConsignacaoAcertoPage(
          consignacao: consignacao,
          formaPagamentoGrade: (data) => FormasDePagamentoGrade(data: data),
        ),
      ),
    );
  },

  ///PROMOCOES E CUPONS:
  '/promocoes': (context) {
    return _rotaProtegida(route: '/promocoes', child: PromocoesPage());
  },
  '/promocao/form': (context) {
    return PromocaoFormPage(idPromocao: args(context)['idPromocao']);
  },
  '/cupons': (context) {
    return _rotaProtegida(route: '/cupons', child: CuponsPage());
  },
  '/cupom/form': (context) {
    return CupomFormPage(idCupom: args(context)['idCupom']);
  },

  '/consignacao_extrato': (context) {
    final argumentos = args(context);
    final consignacao = argumentos['consignacao'] as Consignacao;

    return _rotaProtegida(
      route: '/consignacao_extrato',
      child: ConsignacaoExtratoPage(consignacao: consignacao),
    );
  },

  ///PRODUTOS:
  '/menu_produtos': (context) {
    return _rotaProtegida(
      route: '/menu_produtos',
      child: const MenuProdutosPage(),
    );
  },
  '/tamanhos': (context) {
    return TamanhosPage();
  },
  '/cores': (context) {
    return CoresPage();
  },
  '/estampas': (context) {
    return EstampasPage();
  },
  '/marcas': (context) {
    return MarcasPage();
  },
  '/categorias': (context) {
    return CategoriasPage();
  },
  '/produtos/categoria': (context) {
    return CategoriaPage(idCategoria: args(context)['idCategoria']);
  },
  '/referencias': (context) {
    return const ReferenciasPage();
  },
  '/referencias_pendentes_ncm': (context) {
    return const ReferenciasPendentesNcmPage();
  },
  '/referencias_pendentes_peso': (context) {
    return const ReferenciasPendentesPesoPage();
  },
  // Wizard de cadastro de referência; devolve (pop) o `int?` id criado.
  // Exige PRDFM003 (_componentesDaRota); /referencias segue sem proteção.
  '/referencia_cadastro': (context) {
    final a = args(context) as Map? ?? const {};
    return _rotaProtegida(
      route: '/referencia_cadastro',
      child: ReferenciaCadastroPage(
        nomeInicial: a['nome'] as String?,
        fornecedorInicial: a['fornecedorId'] is int
            ? SelectData(
                id: a['fornecedorId'] as int,
                nome: '${a['fornecedorNome']}',
                data: const {},
              )
            : null,
        corIdsIniciais: ((a['corIds'] as List?) ?? const []).cast<int>(),
        tamanhoIdsIniciais:
            ((a['tamanhoIds'] as List?) ?? const []).cast<int>(),
        fornecedorSeletor: (data) => SeletorPessoa(
          titulo: 'Fornecedor',
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          retornarSomenteId: false,
          onChanged: data.onChanged,
          eFornecedor: true,
          compacto: data.compacto,
        ),
      ),
    );
  },
  '/referencia': (context) {
    return ReferenciaPage(
      idReferencia: args(context)['idReferencia'],
      fornecedorSeletor: (data) => SeletorPessoa(
        titulo: 'Fornecedor',
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        retornarSomenteId: false,
        onChanged: data.onChanged,
        eFornecedor: true,
        compacto: data.compacto,
      ),
    );
  },
  '/codigos_de_barras_da_referencia': (context) {
    return CodigosDeBarrasDaReferenciaPage(
      referenciaId: args(context)['referenciaId'],
    );
  },
  '/selecionar_produtos': (context) {
    final raw = args(context)['idsSelecionados'];
    final idsSelecionados = raw is List
        ? raw
              .map((e) => e is int ? e : int.tryParse(e.toString()))
              .whereType<int>()
              .toList()
        : const <int>[];
    return SelecionarProdutosPage(idsSelecionadosIniciais: idsSelecionados);
  },
  '/selecionar_referencias': (context) {
    final raw = args(context)['idsSelecionados'];
    final idsSelecionados = raw is List
        ? raw
              .map((e) => e is int ? e : int.tryParse(e.toString()))
              .whereType<int>()
              .toList()
        : const <int>[];
    return SelecionarReferenciasPage(idsSelecionadosIniciais: idsSelecionados);
  },
  '/selecionar_referencias_balanco': (context) {
    final raw = args(context)['idsSelecionados'];
    final idsSelecionados = raw is List
        ? raw
              .map((e) => e is int ? e : int.tryParse(e.toString()))
              .whereType<int>()
              .toList()
        : const <int>[];
    return SelecionarReferenciasPage(idsSelecionadosIniciais: idsSelecionados);
  },
  '/consultar_produto': (context) {
    return _rotaProtegida(
      route: '/consultar_produto',
      child: BlocProvider<ConsultarProdutoBloc>.value(
        value: sl<ConsultarProdutoBloc>(),
        child: ConsultarProdutoPage(
          tabelaDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            modo: TabelasDePrecoSeletorModo.unica,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial,
            onChanged: data.onChanged,
            onlyView: data.onlyView,
            titulo: 'Tabela de preço',
          ),
        ),
      ),
    );
  },
  rotaDetalheConsultarProduto: (context) {
    return _rotaProtegida(
      route: rotaDetalheConsultarProduto,
      child: BlocProvider<ConsultarProdutoBloc>.value(
        value: sl<ConsultarProdutoBloc>(),
        child: const ConsultarProdutoDetalhePage(),
      ),
    );
  },
  '/produto': (context) {
    return ProdutoPage(
      referenciaId: args(context)['referenciaId'],
      referenciaNome: args(context)['referenciaNome'],
      corId: args(context)['corId'],
      tamanhoId: args(context)['tamanhoId'],
    );
  },
  '/etiquetas': (context) {
    return _rotaProtegida(route: '/etiquetas', child: EtiquetasPage());
  },
  '/impressao_etiquetas': (context) {
    return _rotaProtegida(
      route: '/impressao_etiquetas',
      child: ImpressaoDeEtiquetasPage(
        itensIniciais: [
          for (final i in (args(context)['itens'] as List?) ?? const [])
            ItemEtiquetaInicial(
              referenciaId: i['referenciaId'] as int,
              referenciaNome: i['referenciaNome'] as String? ?? '',
              produtoId: i['produtoId'] as int,
              quantidade: (i['quantidade'] as num).round(),
            ),
        ],
        tabelasDePrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          onlyView: data.onlyView,
          titulo: 'Tabela de preco',
        ),
      ),
    );
  },
  '/etiquetas_promocao': (context) {
    return _rotaProtegida(
      route: '/etiquetas_promocao',
      child: EtiquetasPromocaoPage(
        tabelasDePrecoSeletor: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          onlyView: data.onlyView,
          titulo: 'Tabela de preco',
        ),
      ),
    );
  },

  //Preços:
  '/tabelas_de_preco': (context) {
    return _rotaProtegida(
      route: '/tabelas_de_preco',
      child: TabelasDePrecoPage(),
    );
  },
  '/selecionar_tabela_de_preco': (context) {
    return SelecionarTabelaDePrecoPage();
  },
  '/tabela_de_preco_detalhe': (context) {
    return TabelaDePrecoDetalhePage(
      idTabelaDePreco: args(context)['idTabelaDePreco'],
    );
  },
  '/preco_da_referencia_page': (context) {
    return PrecoDaReferenciaPage(
      tabelaDePrecoId: args(context)['tabelaDePrecoId'],
      referenciaId: args(context)['referenciaId'],
      referenciaNome: args(context)['referenciaNome'],
      valorInicial: args(context)['valorInicial'],
      imagensDaReferencia: ReferenciaMidiasWidget(
        referenciaId: args(context)['referenciaId'],
      ),
    );
  },
  //Estoque:
  '/gerencia_estoque': (context) {
    return _rotaProtegida(
      route: '/gerencia_estoque',
      child: const _RedirecionarRota(destino: '/entrada_manual_de_produtos'),
    );
  },
  '/estoque': (context) {
    return _rotaProtegida(
      route: '/estoque',
      child: EstoqueSaldoPage(
        seletorCores: (data) => CorSeletor(
          modo: CorSeletorModo.multipla,
          coresSelecionadasIniciais: (data.itemsSelecionadosInicial ?? [])
              .map((s) => CorDto(id: s.id, nome: s.nome, inativo: false))
              .toList(),
          onChanged: data.onChanged,
        ),
        seletorTamanhos: (data) => TamanhoSeletor(
          modo: TamanhoSeletorModo.multipla,
          tamanhosSelecionadosIniciais: (data.itemsSelecionadosInicial ?? [])
              .map((s) => TamanhoDto(id: s.id, nome: s.nome, inativo: false))
              .toList(),
          onChanged: data.onChanged,
        ),
        seletorTabelaPreco: (data) => TabelasDePrecoSeletor(
          modo: TabelasDePrecoSeletorModo.unica,
          itemsSelecionadosInicial: data.itemsSelecionadosInicial,
          onChanged: data.onChanged,
          titulo: 'Tabela de preço',
        ),
        obterPrecosDaTabela: (tabelaDePrecoId) async {
          final precos = await sl<RecuperarPrecosDasReferencias>().call(
            tabelaDePrecoId: tabelaDePrecoId,
          );
          return precos
              .map(
                (p) => PrecoReferenciaEstoque(
                  referenciaId: p.referenciaId,
                  valor: p.valor,
                ),
              )
              .toList();
        },
      ),
    );
  },
  '/historico_estoque': (context) {
    return _rotaProtegida(
      route: '/historico_estoque',
      child: HistoricoEstoquePage(
        obterUsuarios: () async {
          final usuarios = await sl<RecuperarUsuarios>().call();
          return usuarios
              .map((u) => SelectData(id: u.id, nome: u.nome, data: const {}))
              .toList();
        },
        obterCaixas: () async {
          final empresaId = sl<IAcessoGlobalSessao>().empresaIdDaSessao;
          if (empresaId == null) return const [];
          final terminais = await sl<RecuperarTerminais>().call(
            empresaId: empresaId,
          );
          return terminais
              .where((t) => t.id != null)
              .map((t) => SelectData(id: t.id!, nome: t.nome, data: const {}))
              .toList();
        },
      ),
    );
  },
  '/entrada_manual_de_produtos': (context) {
    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/entrada_manual_de_produtos',
        child: EntradaManualDeProdutosPage(
          funcionariosSeletor: (data) => FuncionarioSeletor(
            modo: FuncionarioSeletorModo.unica,
            onChanged: data.onChanged,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
          ),
          tabelasDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            modo: TabelasDePrecoSeletorModo.unica,
            onChanged: data.onChanged,
          ),
        ),
      ),
    );
  },
  '/saida_manual_de_produtos': (context) {
    return _rotaProtegidaPorCaixaAberto(
      child: _rotaProtegida(
        route: '/saida_manual_de_produtos',
        child: EntradaManualDeProdutosPage(
          modo: ModoMovimentacaoManual.saida,
          funcionariosSeletor: (data) => FuncionarioSeletor(
            modo: FuncionarioSeletorModo.unica,
            onChanged: data.onChanged,
            itemsSelecionadosInicial: data.itemsSelecionadosInicial ?? const [],
          ),
          tabelasDePrecoSeletor: (data) => TabelasDePrecoSeletor(
            modo: TabelasDePrecoSeletorModo.unica,
            onChanged: data.onChanged,
          ),
        ),
      ),
    );
  },

  // Balanço:
  '/balancos': (context) {
    return _rotaProtegida(
      route: '/balancos',
      child: BlocProvider(
        create: (_) => sl<BalancoBloc>(),
        child: const BalancosPage(),
      ),
    );
  },
  '/criar_balanco': (context) {
    return _rotaProtegida(
      route: '/criar_balanco',
      child: BlocProvider(
        create: (_) => sl<BalancoBloc>(),
        child: const CriarBalancoPage(),
      ),
    );
  },
  '/detalhes_balanco': (context) {
    final balancoId = args(context)['balancoId'] ?? 0;
    return _rotaProtegida(
      route: '/detalhes_balanco',
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<BalancoBloc>()),
          BlocProvider(create: (_) => sl<BalancoItensBloc>()),
          BlocProvider(create: (_) => sl<LotesBloc>()),
        ],
        child: DetalhesBalancoPage(balancoId: balancoId),
      ),
    );
  },
  '/adicionar_itens_balanco': (context) {
    final balancoId = args(context)['balancoId'] ?? 0;
    return _rotaProtegida(
      route: '/adicionar_itens_balanco',
      child: BlocProvider(
        create: (_) => sl<BalancoBloc>(),
        child: AdicionarItensBalancoPage(balancoId: balancoId),
      ),
    );
  },
  '/criar_lote_balanco': (context) {
    final balancoId = args(context)['balancoId'] ?? 0;
    return _rotaProtegida(
      route: '/criar_lote_balanco',
      child: BlocProvider(
        create: (_) => sl<LoteBloc>(),
        child: CriarLoteBalancoPage(balancoId: balancoId),
      ),
    );
  },
  '/detalhes_lote_balanco': (context) {
    final arguments = args(context);
    final balancoId = arguments['balancoId'] ?? 0;
    final loteId = arguments['loteId'] ?? 0;
    final balancoFinalizado = arguments['balancoFinalizado'] == true;
    return _rotaProtegida(
      route: '/detalhes_lote_balanco',
      child: BlocProvider(
        create: (_) => sl<LoteBloc>(),
        child: DetalhesLoteBalancoPage(
          balancoId: balancoId,
          loteId: loteId,
          balancoFinalizado: balancoFinalizado,
        ),
      ),
    );
  },

  // Comunicados:
  '/comunicados': (context) {
    return _rotaProtegida(
      route: '/comunicados',
      child: const ComunicadosPage(),
    );
  },
  '/comunicados/compor': (context) {
    return _rotaProtegida(
      route: '/comunicados/compor',
      child: const ComporComunicadoPage(),
    );
  },
  '/comunicado': (context) {
    return _rotaProtegida(
      route: '/comunicado',
      child: DetalheComunicadoPage(comunicadoId: args(context)['id']),
    );
  },

  //CONFIGURACOES:
  '/configuracoes': (context) {
    return const ConfiguracoesPage();
  },
  '/configuracao_smtp': (context) {
    return ConfiguracaoSTMPPage();
  },
  '/configuracao_dispositivo': (context) {
    return const ConfiguracaoDispositivoPage();
  },
  '/parametros_empresa': (context) {
    return EmpresaParametrosPage(idEmpresa: args(context)['empresaId']);
  },
  '/nota_fiscal_email_empresa': (context) {
    return EmpresaNotaFiscalEmailPage(idEmpresa: args(context)['empresaId']);
  },
  '/integracao_meta_empresa': (context) {
    return _rotaProtegida(
      route: '/integracao_meta_empresa',
      child: IntegracaoMetaPage(idEmpresa: args(context)['empresaId']),
    );
  },
  '/integracoes_pagamento_empresa': (context) {
    return _rotaProtegida(
      route: '/integracoes_pagamento_empresa',
      child: IntegracoesPagamentoPage(idEmpresa: args(context)['empresaId']),
    );
  },
  // Impressoras:
  '/etiqueta_preview_page': (context) {
    final argumentos = args(context);
    final overridesRaw = argumentos['overrides'];
    final overrides = overridesRaw is Map
        ? overridesRaw.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : null;
    final retornarResultado = argumentos['retornarResultado'] == true;

    return EtiquetaPreviewPage(
      overrides: overrides,
      retornarResultado: retornarResultado,
    );
  },
};

/// Tela do cliente com abas; abas de comercial e resumo entram por builders
/// porque pessoas não depende de comercial.
Widget _clientePage(BuildContext context, ClienteAba aba, {Object? idPessoa}) {
  final id = args(context)['idPessoa'] ?? idPessoa;
  return PessoaVisualizacaoPage(
    idPessoa: id is int ? id : int.parse('$id'),
    aba: aba,
    abaComprasBuilder: (_, idPessoa, __) =>
        ClienteComprasAba(pessoaId: idPessoa),
    abaCreditoBuilder: (_, idPessoa, nome) =>
        ClienteCreditoAba(pessoaId: idPessoa, nome: nome),
    buscarSaldoCredito: (idPessoa) async {
      final r = await sl<BuscarResumoCreditoDevolucao>().call(pessoaId: idPessoa);
      final venc = r.proximoVencimento;
      final hoje = DateTime.now();
      return (
        saldo: r.saldoDisponivel,
        vencem: r.venceEm30Dias,
        dias: venc == null
            ? null
            : DateTime(venc.year, venc.month, venc.day)
                .difference(DateTime(hoje.year, hoje.month, hoje.day))
                .inDays,
      );
    },
    buscarUltimaCompra: (idPessoa) async {
      final empresaId = sl<IAcessoGlobalSessao>().empresaIdDaSessao;
      if (empresaId == null) return null;
      try {
        final dados = await sl<GetComprasDoCliente>().call(
          empresaIds: [empresaId],
          pessoaId: idPessoa,
          limit: 1,
        );
        if (dados.items.isEmpty) return null;
        final p = dados.items.first.data.split('-');
        return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : dados.items.first.data;
      } catch (_) {
        return null;
      }
    },
    aoTransferirCredito: (ctx, idPessoa, nome) async {
      final r = await TransferirCreditoDialogo.mostrar(
        ctx,
        pessoaId: idPessoa,
        nomeDestino: nome,
      );
      if (r != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text('${formatarMoedaBr(r.valorTotal)} transferidos'),
          ),
        );
      }
      return r != null;
    },
  );
}

Map<String, dynamic> args(BuildContext context) =>
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};

ListaSeletores _listaSeletores() => ListaSeletores(
      tabelaDePreco: (data) => TabelasDePrecoSeletor(
        modo: TabelasDePrecoSeletorModo.unica,
        itemsSelecionadosInicial: data.itemsSelecionadosInicial,
        onChanged: data.onChanged,
        onlyView: data.onlyView,
        titulo: 'Tabela de preço',
      ),
      categoria: (data) => CategoriaSeletor(
        modo: CategoriaSeletorModo.multipla,
        idCategoriasSelecionadasIniciais:
            (data.itemsSelecionadosInicial ?? []).map((s) => s.id).toList(),
        onChanged: data.onChanged,
      ),
      subCategoria: ({required categoriaIds, required data}) =>
          SubCategoriaSeletor(
        categoriaIds: categoriaIds,
        idsSelecionadosIniciais:
            (data.itemsSelecionadosInicial ?? []).map((s) => s.id).toList(),
        onChanged: data.onChanged,
      ),
      tamanho: (data) => TamanhoSeletor(
        modo: TamanhoSeletorModo.multipla,
        tamanhosSelecionadosIniciais: (data.itemsSelecionadosInicial ?? [])
            .map((s) => TamanhoDto(id: s.id, nome: s.nome, inativo: false))
            .toList(),
        onChanged: data.onChanged,
      ),
      cor: (data) => CorSeletor(
        modo: CorSeletorModo.multipla,
        coresSelecionadasIniciais: (data.itemsSelecionadosInicial ?? [])
            .map((s) => CorDto(id: s.id, nome: s.nome, inativo: false))
            .toList(),
        onChanged: data.onChanged,
      ),
      promocao: (data) => PromocaoSeletor(
        idsSelecionadosIniciais:
            (data.itemsSelecionadosInicial ?? []).map((s) => s.id).toList(),
        onChanged: data.onChanged,
      ),
    );

Widget _rotaProtegida({required String route, required Widget child}) {
  final componentes = _componentesDaRota[route];
  if (componentes == null || componentes.isEmpty) {
    return child;
  }

  // Deep-link direto no web (ex: F5 numa rota protegida): o boot ainda pode
  // estar carregando usuario/permissoes do cache local quando essa rota e'
  // construida -- checar a permissao nesse instante sempre nega acesso.
  // BlocBuilder reconstroi assim que o AppBloc termina `_onAppIniciou`.
  return BlocBuilder<AppBloc, AppState>(
    bloc: sl<AppBloc>(),
    buildWhen: (previous, current) =>
        previous.statusAutenticacao != current.statusAutenticacao ||
        previous.permissoesDoUsuario != current.permissoesDoUsuario,
    builder: (context, state) {
      if (state.statusAutenticacao == StatusAutenticacao.carregandoDados) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
      }

      if (componentes.any(PermissaoPorNome.acessoPermitido)) {
        return child;
      }

      return const _AcessoNegadoPage();
    },
  );
}

/// Importação de dados é restrita ao usuário [loginDeImportacao]: os demais
/// veem "acesso negado" (o backend recusa de qualquer jeito).
class _SomenteQuemImporta extends StatelessWidget {
  final Widget child;

  const _SomenteQuemImporta({required this.child});

  @override
  Widget build(BuildContext context) =>
      usuarioDaSessaoPodeImportar() ? child : const _AcessoNegadoPage();
}

/// Substitui, sem histórico, a rota atual (uma tela-hub descontinuada) pela
/// primeira filha do acordeão correspondente no menu lateral -- cobre
/// deep-link externo que ainda aponte pra rota antiga.
class _RedirecionarRota extends StatefulWidget {
  final String destino;

  const _RedirecionarRota({required this.destino});

  @override
  State<_RedirecionarRota> createState() => _RedirecionarRotaState();
}

class _RedirecionarRotaState extends State<_RedirecionarRota> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pushReplacementNamed(widget.destino);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}

Widget _rotaProtegidaPorCaixaAberto({required Widget child}) {
  // Mesmo problema do deep-link em _rotaProtegida: no boot direto numa rota
  // protegida (F5 no web), o AppBloc ainda pode estar carregando o caixa da
  // sessão quando essa rota e' construida -- ler a sessão nesse instante
  // sempre acusa "caixa fechado". BlocBuilder reconstroi quando o AppBloc
  // termina `_onAppIniciou`.
  return BlocBuilder<AppBloc, AppState>(
    bloc: sl<AppBloc>(),
    buildWhen: (previous, current) =>
        previous.statusAutenticacao != current.statusAutenticacao ||
        previous.caixaIdDaSessao != current.caixaIdDaSessao,
    builder: (context, state) {
      if (state.statusAutenticacao == StatusAutenticacao.carregandoDados) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
      }

      if (state.caixaIdDaSessao != null) {
        return child;
      }

      return const _CaixaFechadoPage();
    },
  );
}

const Map<String, List<String>> _componentesDaRota = {
  '/referencia_cadastro': ['PRDFM003'],
  '/recibo_fechamento_caixa': ['FCXFP010'],
  '/historico_de_caixas': ['FCXFP008'],
  '/comercial': [
    'PEDFC001',
    'ROMFP001',
    'CONFC001',
    'PROMFC001',
    'CUPFC001',
    'ECOFM001',
    'ECOFM004',
  ],
  '/venda': ['PEDFC001', 'ROMFP001'],
  '/orcamentos': ['PEDFC001', 'ROMFP001'],
  '/devolucao': ['PEDFC001', 'ROMFP001'],
  '/credito_devolucao_movimentacoes': ['PEDFC001', 'ROMFP001'],
  '/consignacoes': ['CONFC001'],
  '/consignacao': ['CONFC002'],
  '/consignacao_abrir': ['CONFP001'],
  '/consignacao_bipagem': ['CONFP001'],
  '/consignacao_acerto': ['CONFP005'],
  '/consignacao_extrato': ['CONFC002'],
  '/documentos_fiscais': ['FISFM001'],
  '/documento_fiscal': ['FISFM001'],
  '/relatorio_fiscal': ['FISFM001'],
  '/configuracao_fiscal': ['FISFM001'],
  '/configuracao_entrega': ['ENTFM001'],
  '/configuracao_frete': ['ENTFM002'],
  '/configuracao_frete_motoboy': ['FRMFM001'],
  '/configuracao_frete_gratis': ['FRGFM001'],
  '/integracao_meta_empresa': ['MCTFM006'],
  '/integracoes_pagamento_empresa': ['ADMFM009'],
  '/ecommerces': ['ECOFM001'],
  '/configuracao_ecommerce': ['ECOFM001'],
  '/ecommerce_referencias': ['ECOFM002'],
  '/ecommerce_agente_ia': ['MCPFM001'],
  '/ecommerce_vitrine': ['ECOFM001'],
  '/ecommerce_pedidos': ['PEDFC001'],
  '/ecommerce_promocoes': ['PROMFC001'],
  '/listas_personalizadas': ['ECOFM004'],
  '/listas_grupos': ['ECOFM004'],
  '/chamar_entregador': ['ENTFM001'],
  '/relatorio_faturamento': ['RELFC001'],
  '/relatorio_curva_abc': ['RELFC002'],
  '/relatorio_clientes_ativos': ['RELFC003'],
  '/relatorio_produtos_defasados': ['RELFC008'],
  '/relatorio_giro_estoque': ['RELFC013'],
  '/relatorio_frequencia_clientes': ['RELFC016'],
  '/relatorio_estoque': ['RELFC014'],
  '/relatorio_movimentacoes': ['RELFC015'],
  '/relatorio_pedidos_contagem': ['RELFC017'],
  '/relatorio_vendas_por_funcionario': ['RELFC004'],
  '/relatorio_pontos_fidelidade': ['RELFC006'],
  '/relatorio_compras_clientes': ['RELFC007'],
  '/relatorio_clientes_aniversariantes': ['RELFC009'],
  '/cliente_compras': ['RELFC010'],
  '/pedidos': ['PEDFC001', 'PEDFM001'],
  '/importar_nfe': ['PEDFM001'],
  '/entrada_contagem': ['PEDFC002'],
  '/entrada_contagem/nova': ['PEDFM001'],
  '/pedido_entrada': ['PEDFC002'],
  '/importar_pedidos_csv': ['IMPFP007'],
  // Qualquer uma das 6 etapas (ver ImportacaoEtapa.permissao); cada etapa confere a sua.
  '/importacao_guiada': ['IMPFP006', 'IMPFP004', 'IMPFP002', 'IMPFP005', 'IMPFP009', 'IMPFP008'],
  '/romaneios': ['ROMFP001'],
  '/vendas': ['ROMFP001'],
  '/romaneios_entrada_manual': ['ROMFP001'],
  '/cancelar_romaneio': ['ROMFP001'],
  '/gerencia_estoque': ['ROMFP001', 'PRDFL001'],
  '/estoque': ['PRDFL001'],
  '/consultar_produto': ['PRDFL002'],
  rotaDetalheConsultarProduto: ['PRDFL002'],
  '/historico_estoque': ['PRDFL001'],
  '/balancos': ['PRDFL001'],
  '/criar_balanco': ['PRDFL001'],
  '/detalhes_balanco': ['PRDFL001'],
  '/adicionar_itens_balanco': ['PRDFL001'],
  '/criar_lote_balanco': ['PRDFL001'],
  '/detalhes_lote_balanco': ['PRDFL001'],
  '/entrada_manual_de_produtos': ['ROMFP001', 'ROMFP002'],
  '/saida_manual_de_produtos': ['ROMFP001', 'ROMFP002'],
  '/pessoas': ['PESFM001', 'PESFC001', 'PESFC002', 'PESFC003'],
  '/menu_produtos': ['PRDFM003', 'PRDFM001', 'PRDFM004', 'PRDFM006'],
  '/selecionar_produtos': ['PRDFM003', 'PRDFM001', 'PRDFM004', 'PRDFM006'],
  '/selecionar_referencias': ['PRDFM003', 'PRDFM001', 'PRDFM004', 'PRDFM006'],
  '/selecionar_referencias_balanco': [
    'PRDFM003',
    'PRDFM001',
    'PRDFM004',
    'PRDFM006',
  ],
  '/etiquetas': ['PRDFM003'],
  '/impressao_etiquetas': ['PRDFM012'],
  // ponytail: reutiliza o componente da impressao de etiquetas ate existir um proprio.
  '/etiquetas_promocao': ['PRDFM012'],
  '/formas_de_pagamento': ['GERFM001'],
  '/lancar_despesa': ['DESFM003'],
  '/despesas_do_caixa': ['FCXFM005'],
  '/despesa_do_caixa': ['FCXFM005'],
  '/controle_despesas': ['DESFM003'],
  '/categoria_despesa': ['DESFM001'],
  '/origem_pagamento_despesa': ['DESFM002'],
  '/fluxo_de_caixa': ['FCXFP001', 'FCXFP002', 'FCXFL001'],
  '/tabelas_de_preco': ['PRDFM010'],
  '/pagamentos_avulsos': ['PAGFM001', 'PAGFP005'],
  '/pagamento_avulso': ['PAGFM001'],
  '/administracao': ['ADMFM001', 'ADMFM004', 'SYSFM001'],
  '/relatorios': [
    'RELFC001',
    'RELFC002',
    'RELFC003',
    'RELFC004',
    'RELFC006',
    'RELFC007',
    'RELFC008',
    'RELFC009',
    'RELFC010',
    'RELFC013',
    'RELFC014',
    'RELFC015',
    'RELFC016',
    'RELFC017',
    'ROMFP001',
    'FCXFP008',
  ],
  '/promocoes': ['PROMFC001'],
  '/cupons': ['CUPFC001'],
  '/comunicados': ['COMFC001'],
  '/comunicados/compor': ['COMFM001'],
  '/comunicado': ['COMFC001'],
};

class _AcessoNegadoPage extends StatelessWidget {
  const _AcessoNegadoPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acesso bloqueado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: 44,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Você não possui permissão para acessar esta funcionalidade. Consulte o administrador do sistema.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaixaFechadoPage extends StatelessWidget {
  const _CaixaFechadoPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caixa fechado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.point_of_sale_outlined,
                size: 44,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Esta funcionalidade requer um caixa aberto neste terminal.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed('/fluxo_de_caixa'),
                icon: const Icon(Icons.point_of_sale_outlined),
                label: const Text('Ir para o caixa'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
