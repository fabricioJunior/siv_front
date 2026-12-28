import 'package:core/equals.dart';

abstract class Ecommerce implements Equatable {
  int? get id;
  int get empresaId;
  String get titulo;
  String? get subtitulo;
  String? get descricao;
  String? get icone;
  int? get empresaEstoqueId;
  int? get tabelaDePrecoId;
  int? get terminalId;
  List<int> get formasDePagamentoIds;
  bool get apagado;
  DateTime? get apagadoEm;

  /// Tolerantes -- `null` quando o backend ainda não devolve. Sem eles, o
  /// selo de contagem no card do canal simplesmente não aparece.
  int? get referenciasPublicadas;
  int? get referenciasRascunho;
  bool get aceitaEntregaSemFrete;
  double get toleranciaFrete;
  String get ordenacaoPadrao;

  factory Ecommerce.create({
    int? id,
    required int empresaId,
    required String titulo,
    String? subtitulo,
    String? descricao,
    String? icone,
    int? empresaEstoqueId,
    int? tabelaDePrecoId,
    int? terminalId,
    List<int> formasDePagamentoIds,
    bool apagado,
    DateTime? apagadoEm,
    int? referenciasPublicadas,
    int? referenciasRascunho,
    bool aceitaEntregaSemFrete,
    double toleranciaFrete,
    String ordenacaoPadrao,
  }) = _EcommerceImpl;

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [
        id,
        empresaId,
        titulo,
        subtitulo,
        descricao,
        icone,
        empresaEstoqueId,
        tabelaDePrecoId,
        terminalId,
        formasDePagamentoIds,
        apagado,
        apagadoEm,
        referenciasPublicadas,
        referenciasRascunho,
        aceitaEntregaSemFrete,
        toleranciaFrete,
        ordenacaoPadrao,
      ];
}

class _EcommerceImpl implements Ecommerce {
  @override
  final int? id;
  @override
  final int empresaId;
  @override
  final String titulo;
  @override
  final String? subtitulo;
  @override
  final String? descricao;
  @override
  final String? icone;
  @override
  final int? empresaEstoqueId;
  @override
  final int? tabelaDePrecoId;
  @override
  final int? terminalId;
  @override
  final List<int> formasDePagamentoIds;
  @override
  final bool apagado;
  @override
  final DateTime? apagadoEm;
  @override
  final int? referenciasPublicadas;
  @override
  final int? referenciasRascunho;
  @override
  final bool aceitaEntregaSemFrete;
  @override
  final double toleranciaFrete;
  @override
  final String ordenacaoPadrao;

  const _EcommerceImpl({
    this.id,
    required this.empresaId,
    required this.titulo,
    this.subtitulo,
    this.descricao,
    this.icone,
    this.empresaEstoqueId,
    this.tabelaDePrecoId,
    this.terminalId,
    this.formasDePagamentoIds = const [],
    this.apagado = false,
    this.apagadoEm,
    this.referenciasPublicadas,
    this.referenciasRascunho,
    this.aceitaEntregaSemFrete = false,
    this.toleranciaFrete = 1.0,
    this.ordenacaoPadrao = 'padrao',
  });

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [
        id,
        empresaId,
        titulo,
        subtitulo,
        descricao,
        icone,
        empresaEstoqueId,
        tabelaDePrecoId,
        terminalId,
        formasDePagamentoIds,
        apagado,
        apagadoEm,
        referenciasPublicadas,
        referenciasRascunho,
        aceitaEntregaSemFrete,
        toleranciaFrete,
        ordenacaoPadrao,
      ];
}
