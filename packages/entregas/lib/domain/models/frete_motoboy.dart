import 'package:core/equals.dart';

double _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

class LinhaFreteMotoboy extends Equatable {
  final int id;
  final String tipo; // bairro | cidade | regiao
  final String nome;
  final String? cidade;
  final List<String> locais;
  final double valor;
  final double? adicionalRetorno;

  const LinhaFreteMotoboy({
    required this.id,
    required this.tipo,
    required this.nome,
    this.cidade,
    this.locais = const [],
    required this.valor,
    this.adicionalRetorno,
  });

  factory LinhaFreteMotoboy.fromJson(Map<String, dynamic> j) =>
      LinhaFreteMotoboy(
        id: j['id'] as int,
        tipo: j['tipo'] as String,
        nome: j['nome'] as String,
        cidade: j['cidade'] as String?,
        locais: (j['locais'] as List?)?.map((e) => '$e').toList() ?? const [],
        valor: _num(j['valor']),
        adicionalRetorno:
            j['adicionalRetorno'] == null ? null : _num(j['adicionalRetorno']),
      );

  @override
  List<Object?> get props =>
      [id, tipo, nome, cidade, locais, valor, adicionalRetorno];
}

class TabelaFreteMotoboy extends Equatable {
  final int id;
  final String nome;
  final bool ativo;
  final double adicionalRetorno;
  final List<LinhaFreteMotoboy> linhas;

  const TabelaFreteMotoboy({
    required this.id,
    required this.nome,
    required this.ativo,
    required this.adicionalRetorno,
    this.linhas = const [],
  });

  factory TabelaFreteMotoboy.fromJson(Map<String, dynamic> j) =>
      TabelaFreteMotoboy(
        id: j['id'] as int,
        nome: j['nome'] as String,
        ativo: j['ativo'] as bool? ?? true,
        adicionalRetorno: _num(j['adicionalRetorno']),
        linhas: (j['linhas'] as List?)
                ?.map((e) =>
                    LinhaFreteMotoboy.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  @override
  List<Object?> get props => [id, nome, ativo, adicionalRetorno, linhas];
}

/// canal: balcao | pedido | ecommerce.
class CanalFreteMotoboy extends Equatable {
  final String canal;
  final int tabelaId;

  const CanalFreteMotoboy({required this.canal, required this.tabelaId});

  factory CanalFreteMotoboy.fromJson(Map<String, dynamic> j) =>
      CanalFreteMotoboy(
        canal: j['canal'] as String,
        tabelaId: j['tabelaId'] as int,
      );

  @override
  List<Object?> get props => [canal, tabelaId];
}
