import 'package:core/equals.dart';

abstract class ConfiguracaoFrete implements Equatable {
  String? get provider;
  bool get ativo;
  String? get clientId;

  /// true = homologação (sandbox).
  bool get sandbox;

  /// Já existe accessToken (OAuth concluído).
  bool get autorizado;

  /// Ids (int) permitidos; configs antigas trazem nomes (String). Vazio = todas.
  List<Object> get transportadoras;

  /// Ids de serviços permitidos. Vazio = todos.
  List<int> get servicos;
}

class ServicoFrete {
  final int id;
  final String nome;
  const ServicoFrete({required this.id, required this.nome});
}

class TransportadoraFrete {
  final int id;
  final String nome;
  final List<ServicoFrete> servicos;
  const TransportadoraFrete({
    required this.id,
    required this.nome,
    this.servicos = const [],
  });
}

/// Agências da cidade da empresa por transportadora.
/// `agencias`: 0 = sem agência; null = consulta falhou (não sugerir nada).
class AgenciasFrete {
  final String? cidade;
  final String? uf;
  final Map<int, int?> porTransportadora;
  const AgenciasFrete({this.cidade, this.uf, this.porTransportadora = const {}});

  bool semAgencia(int transportadoraId) =>
      porTransportadora[transportadoraId] == 0;
}

/// Resolve a config salva (ids ou nomes antigos) para ids de [lista].
Set<int> idsTransportadorasSalvas(
  List<Object> salvas,
  List<TransportadoraFrete> lista,
) {
  final ids = <int>{};
  for (final s in salvas) {
    if (s is num) {
      ids.add(s.toInt());
    } else {
      final nome = '$s'.trim().toLowerCase();
      for (final t in lista) {
        if (t.nome.trim().toLowerCase() == nome) ids.add(t.id);
      }
    }
  }
  return ids;
}
