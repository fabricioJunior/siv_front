import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// "Frete grátis nesta promoção": herdar (null) / ligar (true) / desativar (false).
class FreteGratisPromocaoWidget extends StatefulWidget {
  final bool? ativo;
  final double? valorMinimo;
  final void Function(bool? ativo, double? valorMinimo) onChanged;

  const FreteGratisPromocaoWidget({
    super.key,
    required this.ativo,
    required this.valorMinimo,
    required this.onChanged,
  });

  @override
  State<FreteGratisPromocaoWidget> createState() =>
      _FreteGratisPromocaoWidgetState();
}

class _FreteGratisPromocaoWidgetState extends State<FreteGratisPromocaoWidget> {
  late final _valor = TextEditingController(
    text: widget.valorMinimo?.toStringAsFixed(2).replaceAll('.', ',') ?? '',
  );

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  double? get _min => double.tryParse(_valor.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Frete grátis nesta promoção', style: tema.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<bool?>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: null, label: Text('Herdar')),
            ButtonSegment(value: true, label: Text('Ligar')),
            ButtonSegment(value: false, label: Text('Desativar')),
          ],
          selected: {widget.ativo},
          onSelectionChanged: (s) => widget.onChanged(s.first, _min),
        ),
        const SizedBox(height: 4),
        Text(
          switch (widget.ativo) {
            null => 'Usa a configuração de frete grátis da empresa.',
            true => 'Liga o frete grátis enquanto a promoção vigora.',
            false => 'Desativa o frete grátis enquanto a promoção vigora.',
          },
          style: tema.textTheme.bodySmall,
        ),
        if (widget.ativo != false) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _valor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Valor mínimo de compra (opcional)',
              helperText: 'Altera o mínimo da empresa enquanto vigora.',
              suffixText: 'R\$',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => widget.onChanged(widget.ativo, _min),
          ),
        ],
      ],
    );
  }
}
