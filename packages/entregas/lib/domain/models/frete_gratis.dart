import 'package:core/equals.dart';

/// Grupos: `balcao_pedido` | `ecommerce_ia`.
class ConfiguracaoFreteGratis extends Equatable {
  final String grupo;
  final bool ativo;
  final double? valorMinimo;

  /// Datas inclusivas e opcionais (sem datas = sem prazo).
  final DateTime? dataInicio;
  final DateTime? dataFim;

  /// `valor_fixo` | `percentual_frete` (só `ecommerce_ia`).
  final String modo;
  final double? percentual;

  /// Volume de referência da cotação (cm / kg).
  final double? volumeAltura;
  final double? volumeLargura;
  final double? volumeComprimento;
  final double? volumePeso;

  bool get percentualFrete => modo == 'percentual_frete';

  const ConfiguracaoFreteGratis({
    required this.grupo,
    this.ativo = false,
    this.valorMinimo,
    this.modo = 'valor_fixo',
    this.percentual,
    this.volumeAltura,
    this.volumeLargura,
    this.volumeComprimento,
    this.volumePeso,
    this.dataInicio,
    this.dataFim,
  });

  factory ConfiguracaoFreteGratis.fromJson(Map<String, dynamic> json) {
    final v = json['valorMinimo'];
    double? n(Object? x) => x is num ? x.toDouble() : double.tryParse('$x');
    return ConfiguracaoFreteGratis(
      grupo: json['grupo'] as String,
      ativo: (json['ativo'] as bool?) ?? false,
      valorMinimo: v is num ? v.toDouble() : double.tryParse('$v'),
      modo: (json['modo'] as String?) ?? 'valor_fixo',
      percentual: n(json['percentual']),
      volumeAltura: n(json['volumeAltura']),
      volumeLargura: n(json['volumeLargura']),
      volumeComprimento: n(json['volumeComprimento']),
      volumePeso: n(json['volumePeso']),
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
        'modo': modo,
        'percentual': percentual,
        'volumeAltura': volumeAltura,
        'volumeLargura': volumeLargura,
        'volumeComprimento': volumeComprimento,
        'volumePeso': volumePeso,
        'dataInicio': _data(dataInicio),
        'dataFim': _data(dataFim),
      };

  @override
  List<Object?> get props => [
        grupo,
        ativo,
        valorMinimo,
        modo,
        percentual,
        volumeAltura,
        volumeLargura,
        volumeComprimento,
        volumePeso,
        dataInicio,
        dataFim,
      ];
}

/// Resposta de `GET /e-commerce/{empresaId}/frete-gratis/anuncio?cep=`.
class AnuncioFreteGratis extends Equatable {
  final bool ativo;
  final double? valorMinimo;
  final double? freteReferencia;
  final String? cidade;
  final String? uf;
  final String? motivo;

  const AnuncioFreteGratis({
    required this.ativo,
    this.valorMinimo,
    this.freteReferencia,
    this.cidade,
    this.uf,
    this.motivo,
  });

  factory AnuncioFreteGratis.fromJson(Map<String, dynamic> j) {
    double? n(Object? x) => x is num ? x.toDouble() : double.tryParse('$x');
    final r = j['regiao'];
    return AnuncioFreteGratis(
      ativo: j['ativo'] == true,
      valorMinimo: n(j['valorMinimo']),
      freteReferencia: n(j['freteReferencia']),
      cidade: r is Map ? r['cidade'] as String? : null,
      uf: r is Map ? r['uf'] as String? : null,
      motivo: j['motivo'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [ativo, valorMinimo, freteReferencia, cidade, uf, motivo];
}
