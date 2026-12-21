import 'dart:async';

import 'package:core/bloc.dart';
import 'package:core/equals.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/domain/models/frete_gratis.dart';
import 'package:entregas/domain/use_cases/frete_gratis_use_cases.dart';

sealed class FreteGratisEvent {}

class FreteGratisIniciou extends FreteGratisEvent {}

class FreteGratisSalvou extends FreteGratisEvent {
  final ConfiguracaoFreteGratis configuracao;
  FreteGratisSalvou(this.configuracao);
}

class FreteGratisSimulou extends FreteGratisEvent {
  final String cep;
  FreteGratisSimulou(this.cep);
}

enum FreteGratisStep { inicial, carregando, sucesso, salvando, salvo, falha }

class FreteGratisState extends Equatable {
  final FreteGratisStep step;
  final List<ConfiguracaoFreteGratis> configuracoes;
  final String? erro;
  final bool simulando;
  final AnuncioFreteGratis? simulacao;
  final String? erroSimulacao;

  const FreteGratisState({
    this.step = FreteGratisStep.inicial,
    this.configuracoes = const [],
    this.erro,
    this.simulando = false,
    this.simulacao,
    this.erroSimulacao,
  });

  @override
  List<Object?> get props =>
      [step, configuracoes, erro, simulando, simulacao, erroSimulacao];
}

class FreteGratisBloc extends Bloc<FreteGratisEvent, FreteGratisState> {
  final ListarConfiguracoesFreteGratis _listar;
  final SalvarConfiguracaoFreteGratis _salvar;
  final SimularAnuncioFreteGratis _simular;

  FreteGratisBloc(this._listar, this._salvar, this._simular)
      : super(const FreteGratisState()) {
    on<FreteGratisIniciou>(_onIniciou);
    on<FreteGratisSimulou>(_onSimulou);
    on<FreteGratisSalvou>(_onSalvou);
  }

  FutureOr<void> _onIniciou(
      FreteGratisIniciou e, Emitter<FreteGratisState> emit) async {
    try {
      emit(const FreteGratisState(step: FreteGratisStep.carregando));
      final lista = await _listar();
      emit(FreteGratisState(
          step: FreteGratisStep.sucesso, configuracoes: lista));
    } catch (err, s) {
      emit(FreteGratisState(
        step: FreteGratisStep.falha,
        erro: mensagemDeErroApi(err, 'Falha ao carregar frete grátis.'),
      ));
      addError(err, s);
    }
  }

  FutureOr<void> _onSimulou(
      FreteGratisSimulou e, Emitter<FreteGratisState> emit) async {
    final cep = e.cep.replaceAll(RegExp(r'\D'), '');
    FreteGratisState com({
      bool simulando = false,
      AnuncioFreteGratis? simulacao,
      String? erro,
    }) =>
        FreteGratisState(
          step: state.step,
          configuracoes: state.configuracoes,
          simulando: simulando,
          simulacao: simulacao,
          erroSimulacao: erro,
        );
    if (cep.length != 8) {
      emit(com(erro: 'Informe um CEP com 8 dígitos.'));
      return;
    }
    emit(com(simulando: true));
    try {
      emit(com(simulacao: await _simular(cep)));
    } catch (err, s) {
      emit(com(erro: mensagemDeErroApi(err, 'Falha ao simular o CEP.')));
      addError(err, s);
    }
  }

  FutureOr<void> _onSalvou(
      FreteGratisSalvou e, Emitter<FreteGratisState> emit) async {
    final c = e.configuracao;
    String? invalido;
    bool vazio(double? v) => v == null || v <= 0;
    if (c.percentualFrete) {
      if (c.grupo != 'ecommerce_ia') {
        invalido = 'Percentual do frete só vale para o e-commerce e IA.';
      } else if (c.percentual == null ||
          c.percentual! <= 0 ||
          c.percentual! > 100) {
        invalido = 'Informe o percentual do frete (maior que 0 e até 100).';
      } else if (vazio(c.volumeAltura) ||
          vazio(c.volumeLargura) ||
          vazio(c.volumeComprimento) ||
          vazio(c.volumePeso)) {
        invalido =
            'Informe altura, largura, comprimento e peso do volume de referência.';
      }
    } else if (c.ativo && vazio(c.valorMinimo)) {
      invalido = 'Informe o valor mínimo de compra.';
    }
    if (invalido == null &&
        c.dataInicio != null &&
        c.dataFim != null &&
        c.dataFim!.isBefore(c.dataInicio!)) {
      invalido = 'A data final não pode ser anterior à inicial.';
    }
    if (invalido != null) {
      emit(FreteGratisState(
          step: FreteGratisStep.falha,
          configuracoes: state.configuracoes,
          erro: invalido));
      return;
    }
    try {
      emit(FreteGratisState(
          step: FreteGratisStep.salvando, configuracoes: state.configuracoes));
      await _salvar(c);
      final lista = await _listar();
      emit(FreteGratisState(step: FreteGratisStep.salvo, configuracoes: lista));
    } catch (err, s) {
      emit(FreteGratisState(
        step: FreteGratisStep.falha,
        configuracoes: state.configuracoes,
        erro: mensagemDeErroApi(err, 'Falha ao salvar frete grátis.'),
      ));
      addError(err, s);
    }
  }
}
