import 'package:core/frete_portas.dart';
import 'package:core/injecoes.dart';
import 'package:flutter/material.dart';

/// Pergunta se há retorno do entregador e cota o frete motoboy do [canal]
/// (`balcao` | `pedido`). Retorna o total, ou null se cancelado ou sem
/// cobertura (avisa com SnackBar e a taxa segue manual).
Future<double?> cotarFreteMotoboy(
  BuildContext context, {
  required String canal,
  String? bairro,
  String? cidade,
}) async {
  var retorno = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: const Text('Cotar motoboy'),
        content: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Retorno do entregador'),
          value: retorno,
          onChanged: (v) => setS(() => retorno = v ?? false),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Cotar')),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return null;

  CotacaoFreteMotoboy? cotacao;
  try {
    cotacao = await sl<PortaCotarFreteMotoboy>()
        .cotar(canal: canal, bairro: bairro, cidade: cidade, retorno: retorno);
  } catch (_) {
    cotacao = null;
  }
  if (!context.mounted) return null;
  if (cotacao == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sem frete motoboy para este endereço.')),
    );
    return null;
  }
  return cotacao.total;
}
