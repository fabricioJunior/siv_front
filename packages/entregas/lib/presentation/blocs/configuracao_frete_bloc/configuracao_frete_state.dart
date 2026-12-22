part of 'configuracao_frete_bloc.dart';

class ConfiguracaoFreteState extends Equatable {
  final ConfiguracaoFrete? config;
  final List<TransportadoraFrete> transportadoras;
  final AgenciasFrete? agencias;
  final String? erro;
  final String? urlAutorizacao;
  final ConfiguracaoFreteStep step;

  const ConfiguracaoFreteState({
    this.config,
    this.transportadoras = const [],
    this.agencias,
    this.erro,
    this.urlAutorizacao,
    required this.step,
  });

  const ConfiguracaoFreteState.initial()
      : config = null,
        transportadoras = const [],
        agencias = null,
        erro = null,
        urlAutorizacao = null,
        step = ConfiguracaoFreteStep.inicial;

  ConfiguracaoFreteState copyWith({
    ConfiguracaoFrete? config,
    List<TransportadoraFrete>? transportadoras,
    AgenciasFrete? agencias,
    String? erro,
    String? urlAutorizacao,
    ConfiguracaoFreteStep? step,
  }) {
    return ConfiguracaoFreteState(
      config: config ?? this.config,
      transportadoras: transportadoras ?? this.transportadoras,
      agencias: agencias ?? this.agencias,
      erro: erro,
      urlAutorizacao: urlAutorizacao ?? this.urlAutorizacao,
      step: step ?? this.step,
    );
  }

  @override
  List<Object?> get props => [config, transportadoras, agencias, erro, urlAutorizacao, step];
}

enum ConfiguracaoFreteStep { inicial, carregando, sucesso, salvando, salvo, autorizando, urlPronta, falha }
