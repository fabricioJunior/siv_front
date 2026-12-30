import 'dart:async';

import 'package:comercial/models.dart';
import 'package:comercial/use_cases.dart';
import 'package:core/bloc.dart';
import 'package:core/equals.dart';
import 'package:core/produtos_compartilhados.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:core/seletores.dart';
import 'package:core/sessao.dart';
import 'package:estoque/domain/usecases/balanco_usecases.dart';
import 'package:financeiro/models.dart';
import 'package:financeiro/use_cases.dart';
import 'package:pessoas/domain/usecases/recuperar_cliente_nao_cadastrado.dart';
import 'package:pessoas/domain/models/pessoa.dart';

part 'venda_event.dart';
part 'venda_state.dart';

class VendaBloc extends Bloc<VendaEvent, VendaState> {
  final SalvarListaDeProdutosCompartilhada _salvarListaDeProdutosCompartilhada;
  final CriarPedido _criarPedido;
  final AdicionarItemPedido _adicionarItemPedido;
  final SalvarOrcamento _salvarOrcamento;
  final CarregarOrcamento _carregarOrcamento;
  final ExcluirOrcamento _excluirOrcamento;
  final RecuperarCaixaAberto _recuperarCaixaAberto;
  final ObterBalancoEmAndamentoUseCase _obterBalancoEmAndamento;
  final IAcessoGlobalSessao _acessoGlobalSessao;
  final RecuperarClienteNaoCadastrado _recuperarClienteNaoCadastrado;
  final VerificarExigeClienteNaVenda _verificarExigeClienteNaVenda;
  final RecuperarDescontoMaximoVendedor _recuperarDescontoMaximoVendedor;
  final ReenviarEmailDocumentoFiscal _reenviarEmailDocumentoFiscal;
  final ReprocessarDocumentoFiscal _reprocessarDocumentoFiscal;

  VendaBloc(
    this._salvarListaDeProdutosCompartilhada,
    this._criarPedido,
    this._adicionarItemPedido,
    this._salvarOrcamento,
    this._carregarOrcamento,
    this._excluirOrcamento,
    this._recuperarCaixaAberto,
    this._obterBalancoEmAndamento,
    this._acessoGlobalSessao,
    this._recuperarClienteNaoCadastrado,
    this._verificarExigeClienteNaVenda,
    this._recuperarDescontoMaximoVendedor,
    this._reenviarEmailDocumentoFiscal,
    this._reprocessarDocumentoFiscal,
  ) : super(const VendaState()) {
    on<VendaClienteSelecionado>(_onClienteSelecionado);
    on<VendaClienteNaoCadastradoSolicitado>(
      _onClienteNaoCadastradoSolicitado,
    );
    on<VendaVendedorSelecionado>(_onVendedorSelecionado);
    on<VendaTabelaDePrecoSelecionada>(_onTabelaDePrecoSelecionada);
    on<VendaLeituraSolicitada>(_onLeituraSolicitada);
    on<VendaEdicaoSolicitada>(_onEdicaoSolicitada);
    on<VendaPagamentoSolicitado>(_onPagamentoSolicitado);
    on<VendaPagamentoVoltou>(_onPagamentoVoltou);
    on<VendaDescontoAlterado>(_onDescontoAlterado);
    on<VendaNovaVendaSolicitada>(_onNovaVendaSolicitada);
    on<VendaNotaReenviarSolicitada>(_onNotaReenviarSolicitada);
    on<VendaFinalizarSolicitada>(_onFinalizarSolicitada);
    on<VendaCriarPedidoSolicitado>(_onCriarPedidoSolicitado);
    on<VendaResetSolicitado>(_onResetSolicitado);
    on<VendaOrcamentoSalvarSolicitado>(_onOrcamentoSalvarSolicitado);
    on<VendaOrcamentoCarregarSolicitado>(_onOrcamentoCarregarSolicitado);
    on<VendaOrcamentoExcluirAposFinalizarSolicitado>(
      _onOrcamentoExcluirAposFinalizarSolicitado,
    );
  }

  void _onClienteSelecionado(
    VendaClienteSelecionado event,
    Emitter<VendaState> emit,
  ) {
    emit(
      state.copyWith(clienteSelecionado: event.clienteSelecionado, erro: null),
    );
  }

  // Pré-seleciona a pessoa placebo "Cliente não cadastrado" ao entrar na
  // tela (ou reiniciar o fluxo), pra vendas físicas sem cliente real
  // satisfazerem _validarSelecoes() sem exigir ação extra do operador. Só
  // preenche se o operador ainda não tiver escolhido/trocado o cliente, pra
  // não sobrescrever uma seleção manual já feita nem o cliente carregado de
  // um orçamento. Empresa com exigeClienteNaVenda ativo desabilita esse
  // atalho -- o seletor fica vazio e _validarSelecoes() bloqueia finalizar
  // até o operador escolher um cliente real.
  FutureOr<void> _onClienteNaoCadastradoSolicitado(
    VendaClienteNaoCadastradoSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    final exigeClienteNaVenda = await _carregarExigeClienteNaVenda();
    emit(state.copyWith(exigeClienteNaVenda: exigeClienteNaVenda));

    if (exigeClienteNaVenda) return;
    if (state.clienteSelecionado != null) return;

    try {
      final pessoa = await _recuperarClienteNaoCadastrado();
      if (state.clienteSelecionado != null) return;

      emit(
        state.copyWith(clienteSelecionado: _pessoaToSelectData(pessoa)),
      );
    } catch (e, s) {
      addError(e, s);
    }
  }

  SelectData _pessoaToSelectData(Pessoa pessoa) {
    return SelectData(
      id: pessoa.id ?? 0,
      nome: pessoa.nome,
      data: {
        'id': pessoa.id,
        'nome': pessoa.nome,
        'documento': pessoa.documento,
        'email': pessoa.email,
        'telefone': pessoa.contato,
        'generica': pessoa.generica,
        'enviarNotaPorEmail': pessoa.enviarNotaPorEmail,
      },
    );
  }

  void _onVendedorSelecionado(
    VendaVendedorSelecionado event,
    Emitter<VendaState> emit,
  ) {
    emit(
      state.copyWith(
          vendedorSelecionado: event.vendedorSelecionado, erro: null),
    );
  }

  void _onTabelaDePrecoSelecionada(
    VendaTabelaDePrecoSelecionada event,
    Emitter<VendaState> emit,
  ) {
    emit(
      state.copyWith(
        tabelaDePrecoSelecionada: event.tabelaDePrecoSelecionada,
        erro: null,
      ),
    );
  }

  FutureOr<void> _onLeituraSolicitada(
    VendaLeituraSolicitada event,
    Emitter<VendaState> emit,
  ) async {
    await _sincronizarExigeClienteNaVenda(emit);
    final erro = _validarSelecoes();
    if (erro != null) {
      emit(state.copyWith(erro: erro));
      return;
    }

    final empresaId = _acessoGlobalSessao.empresaIdDaSessao;
    final terminalId = _acessoGlobalSessao.terminalIdDaSessao;
    if (empresaId == null || terminalId == null) {
      emit(
        state.copyWith(
          erro: 'Sessão sem empresa/terminal definidos. Faça login novamente.',
        ),
      );
      return;
    }

    emit(state.copyWith(verificandoCaixa: true, erro: null));

    try {
      final balancoEmAndamento = await _obterBalancoEmAndamento.call();
      if (balancoEmAndamento != null) {
        emit(
          state.copyWith(
            verificandoCaixa: false,
            erro:
                'Balanço #${balancoEmAndamento.id} em andamento — operação bloqueada.',
          ),
        );
        return;
      }

      final caixa = await _recuperarCaixaAberto.call(
        idEmpresa: empresaId,
        idTerminal: terminalId,
      );

      if (caixa == null) {
        emit(
          state.copyWith(
            verificandoCaixa: false,
            erro:
                'Nenhum caixa aberto para este terminal. Abra um caixa antes de continuar.',
          ),
        );
        return;
      }

      final contagemJaEncerrada = caixa.contagem?.encerrada == true;
      if (caixa.situacao != SituacaoCaixa.aberto && !contagemJaEncerrada) {
        emit(
          state.copyWith(
            verificandoCaixa: false,
            erro:
                'Seu caixa está em contagem e não pode receber novas movimentações. '
                'Finalize a contagem ou abra outro caixa antes de continuar.',
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          verificandoCaixa: false,
          step: VendaStep.leitura,
          erro: null,
        ),
      );
    } catch (e, s) {
      emit(
        state.copyWith(
          verificandoCaixa: false,
          erro:
              'Falha ao verificar o caixa e o balanço da sessão. Tente novamente.',
        ),
      );
      addError(e, s);
    }
  }

  void _onEdicaoSolicitada(
    VendaEdicaoSolicitada event,
    Emitter<VendaState> emit,
  ) {
    emit(state.copyWith(step: VendaStep.configuracao, erro: null));
  }

  FutureOr<void> _onPagamentoSolicitado(
    VendaPagamentoSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    await _sincronizarExigeClienteNaVenda(emit);
    final erro = _validarSelecoes() ??
        await _validarDesconto(state.descontoRascunho, event.subtotal);
    if (erro != null) {
      emit(state.copyWith(erro: erro));
      return;
    }

    emit(state.copyWith(step: VendaStep.pagamento, erro: null));
  }

  // Descarta o hash: os itens podem mudar na leitura. Só a falha total do
  // pagamento reaproveita a lista (retry com os mesmos itens).
  void _onPagamentoVoltou(
    VendaPagamentoVoltou event,
    Emitter<VendaState> emit,
  ) {
    emit(
      state.copyWith(
        step: VendaStep.leitura,
        listaCompartilhadaHash: null,
        erro: null,
      ),
    );
  }

  FutureOr<void> _onDescontoAlterado(
    VendaDescontoAlterado event,
    Emitter<VendaState> emit,
  ) async {
    final texto = event.texto.trim();
    final ehPercentual = texto.endsWith('%');
    final numero = texto.isEmpty
        ? 0.0
        : _toDouble(ehPercentual ? texto.substring(0, texto.length - 1) : texto);
    if (numero == null || numero < 0) {
      emit(state.copyWith(erroDesconto: 'Informe um valor válido.'));
      return;
    }

    final desconto = double.parse(
      (ehPercentual ? event.subtotal * numero / 100 : numero).toStringAsFixed(2),
    );
    final erro = await _validarDesconto(desconto, event.subtotal);
    if (erro != null) {
      emit(state.copyWith(erroDesconto: erro));
      return;
    }

    emit(
      state.copyWith(
        descontoRascunho: desconto,
        erroDesconto: null,
        descontoContador: state.descontoContador + 1,
      ),
    );
  }

  // Backend aplica DESCONTO_MAXIMO_VENDEDOR (percentual, 0 = sem limite) só ao
  // desconto manual do receber; aqui trava antes de chegar ao pagamento.
  Future<String?> _validarDesconto(double desconto, double subtotal) async {
    if (desconto <= 0) return null;
    if (desconto > subtotal) {
      return 'O desconto não pode ser maior que o subtotal.';
    }

    final limite = await _carregarDescontoMaximo();
    final percentual = desconto / subtotal * 100;
    if (limite > 0 && percentual > limite + 0.005) {
      return 'Desconto de ${percentual.toStringAsFixed(2)}% excede o limite '
          'de ${limite.toStringAsFixed(limite % 1 == 0 ? 0 : 2)}% permitido '
          'para o vendedor.';
    }
    return null;
  }

  FutureOr<void> _onNovaVendaSolicitada(
    VendaNovaVendaSolicitada event,
    Emitter<VendaState> emit,
  ) {
    // Volta à tela inicial sem cliente (nem o "não cadastrado"): o operador
    // precisa escolher o cliente da próxima venda.
    emit(
      VendaState(
        vendedorSelecionado: state.vendedorSelecionado,
        tabelaDePrecoSelecionada: state.tabelaDePrecoSelecionada,
        exigeClienteNaVenda: state.exigeClienteNaVenda,
      ),
    );
  }

  FutureOr<void> _onNotaReenviarSolicitada(
    VendaNotaReenviarSolicitada event,
    Emitter<VendaState> emit,
  ) async {
    final documento = event.documentoFiscal;
    try {
      if (documento.status == 'emitida') {
        await _reenviarEmailDocumentoFiscal(documento.id);
      } else {
        await _reprocessarDocumentoFiscal(documento.id);
      }
      emit(
        state.copyWith(
          avisoNota: documento.status == 'emitida'
              ? 'Nota reenviada por e-mail.'
              : 'Nota enviada para nova tentativa de emissão.',
        ),
      );
      emit(state.copyWith(avisoNota: null));
    } catch (e, s) {
      emit(
        state.copyWith(
          erro: mensagemDeErroApi(e, 'Não foi possível reenviar a nota.'),
        ),
      );
      addError(e, s);
    }
  }

  FutureOr<void> _onFinalizarSolicitada(
    VendaFinalizarSolicitada event,
    Emitter<VendaState> emit,
  ) async {
    await _sincronizarExigeClienteNaVenda(emit);
    final erroSelecao = _validarSelecoes();
    if (erroSelecao != null) {
      emit(state.copyWith(erro: erroSelecao));
      return;
    }

    final produtos = _mapearProdutos(event.itens);
    if (produtos.isEmpty) {
      emit(
        state.copyWith(
          erro: 'Adicione ao menos um produto para finalizar a venda.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        processando: true,
        processoAtual: VendaProcesso.finalizarVenda,
        erro: null,
      ),
    );

    try {
      final hash = state.listaCompartilhadaHash ??
          (await _salvarListaDeProdutosCompartilhada(
            listaCompartilhada: ListaDeProdutosCompartilhada.criar(
              origem: OrigemCompartilhadaTipo.venda,
              pessoaId: state.clienteSelecionado?.id,
              funcionarioId: state.vendedorSelecionado?.id,
              tabelaPrecoId: state.tabelaDePrecoSelecionada?.id,
            ),
            produtos: produtos,
          ))
              .hash;

      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          listaCompartilhadaHash: hash,
          finalizacaoContador: state.finalizacaoContador + 1,
          formasDePagamentoRealizadas: event.formasDePagamentoRealizadas
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false),
          valorDesconto: event.valorDesconto,
          valorTaxaEntrega: event.valorTaxaEntrega,
          descontosItens: event.descontosItens
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false),
          descontosPromocao: event.descontosPromocao
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false),
          cupons: event.cupons,
          incluirCpfNaNota: event.incluirCpfNaNota,
          cpfNaNota: event.cpfNaNota,
          pontuarFidelidade: event.pontuarFidelidade,
          resgatePontos: event.resgatePontos,
          enviarNotaPorEmail: event.enviarNotaPorEmail,
          emailNota: event.emailNota,
          erro: null,
        ),
      );
    } catch (e, s) {
      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          erro: mensagemDeErroApi(
              e, 'Falha ao preparar a venda. Tente novamente.'),
        ),
      );
      addError(e, s);
    }
  }

  FutureOr<void> _onCriarPedidoSolicitado(
    VendaCriarPedidoSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    await _sincronizarExigeClienteNaVenda(emit);
    final erroSelecao = _validarSelecoes();
    if (erroSelecao != null) {
      emit(state.copyWith(erro: erroSelecao));
      return;
    }

    if (state.clienteSelecionado?.data['generica'] == true) {
      emit(
        state.copyWith(
          erro: 'Pedido exige cliente cadastrado. Selecione um cliente '
              'diferente do genérico.',
        ),
      );
      return;
    }

    final produtos = _mapearProdutos(event.itens);
    if (produtos.isEmpty) {
      emit(
        state.copyWith(
          erro: 'Adicione ao menos um produto para criar o pedido.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        processando: true,
        processoAtual: VendaProcesso.criarPedido,
        erro: null,
      ),
    );

    try {
      await _salvarListaDeProdutosCompartilhada(
        listaCompartilhada: ListaDeProdutosCompartilhada.criar(
          origem: OrigemCompartilhadaTipo.venda,
          pessoaId: state.clienteSelecionado?.id,
          funcionarioId: state.vendedorSelecionado?.id,
          tabelaPrecoId: state.tabelaDePrecoSelecionada?.id,
        ),
        produtos: produtos,
      );

      final agora = DateTime.now();
      final observacao = StringBuffer('Pedido criado pela tela de venda.')
        ..write(' Itens: ${event.quantidadeProdutos}.')
        ..write(
          ' Valor total: R\$ ${event.valorTotal.toStringAsFixed(2).replaceAll('.', ',')}.',
        );

      final pedido = await _criarPedido(
        Pedido.create(
          pessoaId: state.clienteSelecionado?.id,
          funcionarioId: state.vendedorSelecionado?.id,
          tabelaPrecoId: state.tabelaDePrecoSelecionada?.id,
          dataBasePagamento: agora,
          previsaoDeFaturamento: agora,
          previsaoDeEntrega: agora,
          parcelas: 1,
          intervalo: 30,
          tipo: 'venda',
          fiscal: false,
          observacao: observacao.toString(),
        ),
      );

      final pedidoId = pedido.id;
      if (pedidoId != null) {
        for (final produto in produtos) {
          await _adicionarItemPedido(
            pedidoId,
            produtoId: produto.produtoId,
            quantidade: produto.quantidade.toDouble(),
          );
        }
      }

      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          pedidoCriadoId: pedidoId,
          erro: null,
        ),
      );
    } catch (e, s) {
      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          erro:
              mensagemDeErroApi(e, 'Falha ao criar o pedido. Tente novamente.'),
        ),
      );
      addError(e, s);
    }
  }

  void _onResetSolicitado(
    VendaResetSolicitado event,
    Emitter<VendaState> emit,
  ) {
    emit(const VendaState());
  }

  FutureOr<void> _onOrcamentoSalvarSolicitado(
    VendaOrcamentoSalvarSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    await _sincronizarExigeClienteNaVenda(emit);
    final erroSelecao = _validarSelecoes();
    if (erroSelecao != null) {
      emit(state.copyWith(erro: erroSelecao));
      return;
    }

    final produtos = _mapearProdutos(event.itens);
    if (produtos.isEmpty) {
      emit(
        state.copyWith(
          erro: 'Adicione ao menos um produto para salvar o orçamento.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        processando: true,
        processoAtual: VendaProcesso.salvarOrcamento,
        erro: null,
      ),
    );

    try {
      final orcamento = await _salvarOrcamento(
        OrcamentoLocal.criar(
          hash: state.orcamentoId,
          clienteId: state.clienteSelecionado?.id,
          clienteNome: state.clienteSelecionado?.nome,
          funcionarioId: state.vendedorSelecionado?.id,
          funcionarioNome: state.vendedorSelecionado?.nome,
          tabelaPrecoId: state.tabelaDePrecoSelecionada?.id,
          tabelaPrecoNome: state.tabelaDePrecoSelecionada?.nome,
          itens: produtos,
        ),
      );

      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          orcamentoId: orcamento.hash,
          orcamentoSalvoContador: state.orcamentoSalvoContador + 1,
          erro: null,
        ),
      );
    } catch (e, s) {
      emit(
        state.copyWith(
          processando: false,
          processoAtual: null,
          erro: mensagemDeErroApi(
              e, 'Falha ao salvar o orçamento. Tente novamente.'),
        ),
      );
      addError(e, s);
    }
  }

  FutureOr<void> _onOrcamentoCarregarSolicitado(
    VendaOrcamentoCarregarSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    try {
      final orcamento = await _carregarOrcamento(event.hash);
      if (orcamento == null) {
        emit(state.copyWith(erro: 'Orçamento não encontrado.'));
        return;
      }

      emit(
        state.copyWith(
          step: VendaStep.leitura,
          clienteSelecionado: orcamento.clienteId == null
              ? null
              : SelectData(
                  id: orcamento.clienteId!,
                  nome: orcamento.clienteNome ?? '',
                  data: const {},
                ),
          vendedorSelecionado: orcamento.funcionarioId == null
              ? null
              : SelectData(
                  id: orcamento.funcionarioId!,
                  nome: orcamento.funcionarioNome ?? '',
                  data: const {},
                ),
          tabelaDePrecoSelecionada: orcamento.tabelaPrecoId == null
              ? null
              : SelectData(
                  id: orcamento.tabelaPrecoId!,
                  nome: orcamento.tabelaPrecoNome ?? '',
                  data: const {},
                ),
          orcamentoId: orcamento.hash,
          orcamentoItensPreCarregados: orcamento.itens,
          erro: null,
        ),
      );
    } catch (e, s) {
      emit(state.copyWith(
          erro: mensagemDeErroApi(e, 'Falha ao carregar o orçamento.')));
      addError(e, s);
    }
  }

  FutureOr<void> _onOrcamentoExcluirAposFinalizarSolicitado(
    VendaOrcamentoExcluirAposFinalizarSolicitado event,
    Emitter<VendaState> emit,
  ) async {
    try {
      await _excluirOrcamento(event.hash);
    } catch (e, s) {
      addError(e, s);
    }
  }

  // Memoizado: VendaClienteNaoCadastradoSolicitado dispara esse fetch no
  // início da tela, mas é um evento concorrente como qualquer outro (bloc
  // não serializa por padrão) -- sem isso, um operador rápido conseguia
  // chamar leitura/finalizar/pedido/orçamento ANTES do fetch da empresa
  // terminar, com state.exigeClienteNaVenda ainda no valor default (false),
  // furando o bloqueio. Compartilhar a mesma Future garante que toda
  // chamada (inclusive a primeira) espera o resultado real antes de validar.
  Future<bool>? _exigeClienteNaVendaFuture;

  Future<bool> _carregarExigeClienteNaVenda() {
    return _exigeClienteNaVendaFuture ??= () async {
      final empresaId = _acessoGlobalSessao.empresaIdDaSessao;
      if (empresaId == null) return false;
      try {
        return await _verificarExigeClienteNaVenda(empresaId: empresaId);
      } catch (e, s) {
        addError(e, s);
        return false;
      }
    }();
  }

  Future<double>? _descontoMaximoFuture;

  Future<double> _carregarDescontoMaximo() {
    return _descontoMaximoFuture ??= () async {
      final empresaId = _acessoGlobalSessao.empresaIdDaSessao;
      if (empresaId == null) return 0.0;
      try {
        return await _recuperarDescontoMaximoVendedor(empresaId: empresaId);
      } catch (e, s) {
        addError(e, s);
        return 0.0;
      }
    }();
  }

  Future<void> _sincronizarExigeClienteNaVenda(
    Emitter<VendaState> emit,
  ) async {
    final exigeClienteNaVenda = await _carregarExigeClienteNaVenda();
    if (exigeClienteNaVenda != state.exigeClienteNaVenda) {
      emit(state.copyWith(exigeClienteNaVenda: exigeClienteNaVenda));
    }
  }

  String? _validarSelecoes() {
    if (state.clienteSelecionado == null) {
      return 'Selecione um cliente para continuar.';
    }

    if (state.exigeClienteNaVenda &&
        state.clienteSelecionado?.data['generica'] == true) {
      return 'Selecione um cliente cadastrado para continuar.';
    }

    if (state.vendedorSelecionado == null) {
      return 'Selecione um vendedor para continuar.';
    }

    if (state.tabelaDePrecoSelecionada == null) {
      return 'Selecione uma tabela de preço para continuar.';
    }

    return null;
  }

  List<ProdutoCompartilhado> _mapearProdutos(List<Map<String, dynamic>> itens) {
    final produtos = <ProdutoCompartilhado>[];

    for (final item in itens) {
      final produtoId =
          _toInt(item['produtoId'] ?? item['id'] ?? item['produto']);
      final quantidade = _toInt(
        item['quantidade'] ?? item['quantidadeLida'] ?? item['qtd'],
      );

      if (produtoId == null || quantidade == null || quantidade <= 0) {
        continue;
      }

      produtos.add(
        ProdutoCompartilhado.create(
          produtoId: produtoId,
          quantidade: quantidade,
          valorUnitario: _toDouble(
                  item['valorUnitario'] ?? item['preco'] ?? item['valor']) ??
              0,
          nome: item['nome']?.toString() ?? item['descricao']?.toString() ?? '',
          corNome: item['corNome']?.toString() ?? item['cor']?.toString() ?? '',
          tamanhoNome: item['tamanhoNome']?.toString() ??
              item['tamanho']?.toString() ??
              '',
          estampaNome: item['estampaNome']?.toString() ??
              item['estampa']?.toString() ??
              '',
        ),
      );
    }

    return produtos;
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  double? _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().replaceAll(',', '.') ?? '');
  }
}
