import 'package:core/equals.dart';

/// Grupos: `balcao_pedido` | `ecommerce_ia`.
class ConfiguracaoFreteGratis extends Equatable {
  final String grupo;
  final bool ativo;
  final double? valorMinimo;

  /// Datas inclusivas e opcionais (sem datas = sem prazo).
  final DateTime? dataInicio;
  final DateTime? dataFim;

  const ConfiguracaoFreteGratis({
    required this.grupo,
    this.ativo = false,
    this.valorMinimo,
    this.dataInicio,
    this.dataFim,
  });

  factory ConfiguracaoFreteGratis.fromJson(Map<String, dynamic> json) {
    final v = json['valorMinimo'];
    return ConfiguracaoFreteGratis(
      grupo: json['grupo'] as String,
      ativo: (json['ativo'] as bool?) ?? false,
      valorMinimo: v is num ? v.toDouble() : double.tryParse('$v'),
      dataInicio: DateTime.tryParse('${json['dataInicio'] ?? ''}'),
      dataFim: DateTime.tryParse('${json['dataFim'] ?? ''}'),
    );
  }

  static String? _data(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'ativo': ativo,
        'valorMinimo': valorMinimo,
        'dataInicio': _data(dataInicio),
        'dataFim': _data(dataFim),
      };

  @override
  List<Object?> get props => [grupo, ativo, valorMinimo, dataInicio, dataFim];
}
