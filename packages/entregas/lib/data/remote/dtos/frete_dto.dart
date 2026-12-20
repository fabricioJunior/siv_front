import 'package:core/equals.dart';
import 'package:entregas/domain/models/frete.dart';

class ConfiguracaoFreteDto extends Equatable implements ConfiguracaoFrete {
  @override
  final String? provider;
  @override
  final bool ativo;
  @override
  final List<Object> transportadoras;
  @override
  final List<int> servicos;
  @override
  final String? clientId;
  @override
  final bool sandbox;
  @override
  final bool autorizado;

  const ConfiguracaoFreteDto({
    this.provider,
    required this.ativo,
    this.transportadoras = const [],
    this.servicos = const [],
    this.clientId,
    this.sandbox = true,
    this.autorizado = false,
  });

  factory ConfiguracaoFreteDto.fromJson(Map<String, dynamic> json) {
    final config = json['configuracao'] as Map<String, dynamic>?;
    return ConfiguracaoFreteDto(
      provider: json['provider'] as String?,
      ativo: (json['ativo'] as bool?) ?? false,
      transportadoras:
          ((config?['transportadoras'] as List<dynamic>?) ?? const [])
              .map<Object>((e) => e is num ? e.toInt() : e.toString())
              .toList(),
      servicos: ((config?['servicos'] as List<dynamic>?) ?? const [])
          .whereType<num>()
          .map((e) => e.toInt())
          .toList(),
      clientId: config?['clientId'] as String?,
      sandbox: (config?['sandbox'] as bool?) ?? true,
      autorizado: config?['accessToken'] != null,
    );
  }

  @override
  List<Object?> get props => [provider, ativo, transportadoras, servicos, clientId, sandbox, autorizado];
}
