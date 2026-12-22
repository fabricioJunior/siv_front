import 'dart:async';

import 'package:core/bloc.dart';
import 'package:core/equals.dart';
import 'package:core/remote_data_sourcers.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';
import 'package:entregas/domain/use_cases/frete_motoboy_use_cases.dart';

sealed class FreteMotoboyEvent {}

class FreteMotoboyIniciou extends FreteMotoboyEvent {}

class FreteMotoboyTabelaSalva extends FreteMotoboyEvent {
  final int? id;
  final String nome;
  final bool ativo;
  final double adicionalRetorno;
  FreteMotoboyTabelaSalva({
    this.id,
    required this.nome,
    required this.ativo,
    required this.adicionalRetorno,
  });
}

class FreteMotoboyTabelaExcluida extends FreteMotoboyEvent {
  final int id;
  FreteMotoboyTabelaExcluida(this.id);
}

class FreteMotoboyLinhaSalva extends FreteMotoboyEvent {
  final int tabelaId;
  final int? linhaId;
  final Map<String, dynamic> dados;
  FreteMotoboyLinhaSalva(this.tabelaId, this.dados, {this.linhaId});
}

class FreteMotoboyLinhaExcluida extends FreteMotoboyEvent {
  final int tabelaId;
  final int linhaId;
  FreteMotoboyLinhaExcluida(this.tabelaId, this.linhaId);
}

class FreteMotoboyCanalVinculado extends FreteMotoboyEvent {
  final String canal;
  final int? tabelaId;
  FreteMotoboyCanalVinculado(this.canal, this.tabelaId);
}

enum FreteMotoboyStep { inicial, carregando, sucesso, falha }

class FreteMotoboyState extends Equatable {
  final FreteMotoboyStep step;
  final List<TabelaFreteMotoboy> tabelas;
  final List<CanalFreteMotoboy> canais;
  final String? erro;

  const FreteMotoboyState({
    this.step = FreteMotoboyStep.inicial,
    this.tabelas = const [],
    this.canais = const [],
    this.erro,
  });

  int? tabelaDoCanal(String canal) {
    for (final c in canais) {
      if (c.canal == canal) return c.tabelaId;
    }
    return null;
  }

  @override
  List<Object?> get props => [step, tabelas, canais, erro];
}

class FreteMotoboyBloc extends Bloc<FreteMotoboyEvent, FreteMotoboyState> {
  final ListarTabelasFreteMotoboy _listarTabelas;
  final ObterTabelaFreteMotoboy _obterTabela;
  final SalvarTabelaFreteMotoboy _salvarTabela;
  final ExcluirTabelaFreteMotoboy _excluirTabela;
  final SalvarLinhaFreteMotoboy _salvarLinha;
  final ExcluirLinhaFreteMotoboy _excluirLinha;
  final ListarCanaisFreteMotoboy _listarCanais;
  final VincularCanalFreteMotoboy _vincularCanal;

  FreteMotoboyBloc(
    this._listarTabelas,
    this._obterTabela,
    this._salvarTabela,
    this._excluirTabela,
    this._salvarLinha,
    this._excluirLinha,
    this._listarCanais,
    this._vincularCanal,
  ) : super(const FreteMotoboyState()) {
    on<FreteMotoboyIniciou>((e, emit) => _executar(emit, () async {}));
    on<FreteMotoboyTabelaSalva>((e, emit) => _executar(
          emit,
          () => _salvarTabela(
            id: e.id,
            nome: e.nome,
            ativo: e.ativo,
            adicionalRetorno: e.adicionalRetorno,
          ),
        ));
    on<FreteMotoboyTabelaExcluida>(
        (e, emit) => _executar(emit, () => _excluirTabela(e.id)));
    on<FreteMotoboyLinhaSalva>((e, emit) => _executar(
        emit, () => _salvarLinha(e.tabelaId, linhaId: e.linhaId, dados: e.dados)));
    on<FreteMotoboyLinhaExcluida>(
        (e, emit) => _executar(emit, () => _excluirLinha(e.tabelaId, e.linhaId)));
    on<FreteMotoboyCanalVinculado>(
        (e, emit) => _executar(emit, () => _vincularCanal(e.canal, e.tabelaId)));
  }

  /// Executa a ação (se houver) e recarrega tabelas (com linhas) e canais.
  Future<void> _executar(
    Emitter<FreteMotoboyState> emit,
    Future<void> Function() acao,
  ) async {
    try {
      emit(FreteMotoboyState(
        step: FreteMotoboyStep.carregando,
        tabelas: state.tabelas,
        canais: state.canais,
      ));
      await acao();
      final lista = await _listarTabelas();
      final tabelas =
          await Future.wait(lista.map((t) => _obterTabela(t.id)));
      final canais = await _listarCanais();
      emit(FreteMotoboyState(
        step: FreteMotoboyStep.sucesso,
        tabelas: tabelas,
        canais: canais,
      ));
    } catch (e, s) {
      emit(FreteMotoboyState(
        step: FreteMotoboyStep.falha,
        tabelas: state.tabelas,
        canais: state.canais,
        erro: mensagemDeErroApi(e, 'Falha na operação de frete motoboy.'),
      ));
      addError(e, s);
    }
  }
}
