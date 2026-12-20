import 'package:core/frete_portas.dart';
import 'package:core/injecoes.dart';
import 'package:flutter/material.dart';

String _moeda(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

/// Avalia o frete grátis do [canal] (`balcao` | `pedido`). Falha = null: a
/// venda segue sem bloquear.
Future<AvaliacaoFreteGratis?> avaliarFreteGratis({
  required String canal,
  required double valorCompra,
}) async {
  if (valorCompra <= 0) return null;
  try {
    return await sl<PortaAvaliarFreteGratis>()
        .avaliar(canal: canal, valorCompra: valorCompra);
  } catch (_) {
    return null;
  }
}

String textoFreteGratisAplicado(AvaliacaoFreteGratis a) =>
    'Frete grátis aplicado'
    '${a.valorMinimo != null ? ' (compra ≥ ${_moeda(a.valorMinimo!)})' : ''}';

/// Aviso discreto de frete grátis sob o campo de taxa de entrega.
/// Reavalia quando [valorCompra] muda (não briga com edição manual da taxa).
/// Com [autoAplicar] e frete grátis, chama [onZerarTaxa] se [taxaAtual] > 0;
/// sem [autoAplicar] oferece um botão para zerar.
class FreteGratisAviso extends StatefulWidget {
  final String canal;
  final double valorCompra;
  final double taxaAtual;

  /// Há entrega em curso (taxa informada ou painel aberto): habilita o texto
  /// "Faltam R$ Y".
  final bool emEntrega;
  final bool autoAplicar;
  final VoidCallback onZerarTaxa;

  const FreteGratisAviso({
    super.key,
    required this.canal,
    required this.valorCompra,
    required this.taxaAtual,
    required this.emEntrega,
    required this.onZerarTaxa,
    this.autoAplicar = true,
  });

  @override
  State<FreteGratisAviso> createState() => _FreteGratisAvisoState();
}

class _FreteGratisAvisoState extends State<FreteGratisAviso> {
  AvaliacaoFreteGratis? _aval;
  bool _aplicou = false;

  @override
  void initState() {
    super.initState();
    _avaliar();
  }

  @override
  void didUpdateWidget(FreteGratisAviso old) {
    super.didUpdateWidget(old);
    if (old.valorCompra != widget.valorCompra || old.canal != widget.canal) {
      _avaliar();
    }
  }

  Future<void> _avaliar() async {
    final valor = widget.valorCompra;
    final a = await avaliarFreteGratis(canal: widget.canal, valorCompra: valor);
    if (!mounted || valor != widget.valorCompra) return;
    setState(() => _aval = a);
    if (a != null && a.gratis && widget.autoAplicar && widget.taxaAtual > 0) {
      _aplicou = true;
      widget.onZerarTaxa();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _aval;
    if (a == null) return const SizedBox.shrink();
    final estilo = Theme.of(context).textTheme.bodySmall;
    if (a.gratis) {
      if (!widget.emEntrega && !_aplicou) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(textoFreteGratisAplicado(a),
                  style: estilo?.copyWith(color: Colors.green.shade700)),
            ),
            if (!widget.autoAplicar && widget.taxaAtual > 0)
              TextButton(
                onPressed: widget.onZerarTaxa,
                child: const Text('Zerar taxa'),
              ),
          ],
        ),
      );
    }
    final falta = a.falta;
    if (!widget.emEntrega || falta == null || falta <= 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text('Faltam ${_moeda(falta)} para frete grátis', style: estilo),
    );
  }
}
