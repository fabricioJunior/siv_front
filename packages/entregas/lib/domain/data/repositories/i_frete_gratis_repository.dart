import 'package:core/frete_portas.dart';
import 'package:entregas/domain/models/frete_gratis.dart';

abstract class IFreteGratisRepository {
  Future<List<ConfiguracaoFreteGratis>> listarConfiguracoes();
  Future<void> salvarConfiguracao(ConfiguracaoFreteGratis configuracao);
  Future<AvaliacaoFreteGratis> avaliar({
    required String canal,
    required double valorCompra,
  });
}
