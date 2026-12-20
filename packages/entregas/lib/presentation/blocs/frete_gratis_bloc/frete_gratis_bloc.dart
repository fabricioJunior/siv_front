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

enum FreteGratisStep { inicial, carregando, sucesso, salvando, salvo, falha }

class FreteGratisState extends Equatable {
  final FreteGratisStep step;
  final List<ConfiguracaoFreteGratis> configuracoes;
  final String? erro;

  const FreteGratisState({
    this.step = FreteGratisStep.inicial,
    this.configuracoes = const [],
    this.erro,
  });

  @override
  List<Object?> get props => [step, configuracoes, erro];
}

class FreteGratisBloc extends Bloc<FreteGratisEvent, FreteGratisState> {
  final ListarConfiguracoesFreteGratis _listar;
  final SalvarConfiguracaoFreteGratis _salvar;

  FreteGratisBloc(this._listar, this._salvar) : super(const FreteGratisState()) {
    on<FreteGratisIniciou>(_onIniciou);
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

  FutureOr<void> _onSalvou(
      FreteGratisSalvou e, Emitter<FreteGratisState> emit) async {
    final c = e.configuracao;
    String? invalido;
    if (c.ativo && (c.valorMinimo == null || c.valorMinimo! <= 0)) {
      invalido = 'Informe o valor mínimo de compra.';
    } else if (c.dataInicio != null &&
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
