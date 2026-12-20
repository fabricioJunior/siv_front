import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:entregas/domain/models/frete_gratis.dart';
import 'package:entregas/presentation/blocs/frete_gratis_bloc/frete_gratis_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _grupos = {
  'balcao_pedido': 'Balcão e pedidos',
  'ecommerce_ia': 'E-commerce e inteligência artificial',
};

class ConfiguracaoFreteGratisPage extends StatefulWidget {
  const ConfiguracaoFreteGratisPage({super.key});

  @override
  State<ConfiguracaoFreteGratisPage> createState() =>
      _ConfiguracaoFreteGratisPageState();
}

class _ConfiguracaoFreteGratisPageState
    extends State<ConfiguracaoFreteGratisPage> {
  late final FreteGratisBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<FreteGratisBloc>()..add(FreteGratisIniciou());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FreteGratisBloc>.value(
      value: _bloc,
      child: BlocConsumer<FreteGratisBloc, FreteGratisState>(
        listenWhen: (a, b) => a.step != b.step,
        listener: (context, s) {
          if (s.step == FreteGratisStep.falha) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(s.erro ?? 'Falha.'),
                  backgroundColor: Colors.red),
            );
          } else if (s.step == FreteGratisStep.salvo) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Frete grátis salvo.')),
            );
          }
        },
        builder: (context, state) {
          final carregando = state.step == FreteGratisStep.carregando ||
              state.step == FreteGratisStep.inicial;
          return Scaffold(
            appBar: AppBar(title: const Text('Frete grátis')),
            body: carregando
                ? const Center(child: CircularProgressIndicator())
                : state.configuracoes.isEmpty
                    ? Center(
                        child: TextButton(
                          onPressed: () => _bloc.add(FreteGratisIniciou()),
                          child: const Text('Tentar novamente'),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Text(
                            'Uma promoção pode alterar o valor mínimo ou '
                            'desativar o frete grátis enquanto estiver vigente.',
                          ),
                          const SizedBox(height: 12),
                          for (final c in state.configuracoes)
                            _SecaoFreteGratis(
                              key: ValueKey(c),
                              config: c,
                              salvando:
                                  state.step == FreteGratisStep.salvando,
                              onSalvar: (n) => _bloc.add(FreteGratisSalvou(n)),
                            ),
                        ],
                      ),
          );
        },
      ),
    );
  }
}

class _SecaoFreteGratis extends StatefulWidget {
  final ConfiguracaoFreteGratis config;
  final bool salvando;
  final void Function(ConfiguracaoFreteGratis) onSalvar;

  const _SecaoFreteGratis({
    super.key,
    required this.config,
    required this.salvando,
    required this.onSalvar,
  });

  @override
  State<_SecaoFreteGratis> createState() => _SecaoFreteGratisState();
}

class _SecaoFreteGratisState extends State<_SecaoFreteGratis> {
  late bool _ativo = widget.config.ativo;
  late bool _comDuracao =
      widget.config.dataInicio != null || widget.config.dataFim != null;
  late DateTime? _inicio = widget.config.dataInicio;
  late DateTime? _fim = widget.config.dataFim;
  late final _valor = TextEditingController(
    text: widget.config.valorMinimo
            ?.toStringAsFixed(2)
            .replaceAll('.', ',') ??
        '',
  );

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  String _fmt(DateTime? d) => d == null
      ? 'Sem data'
      : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _escolher(bool inicio) async {
    final atual = (inicio ? _inicio : _fim) ?? DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: atual,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() => inicio ? _inicio = d : _fim = d);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_grupos[widget.config.grupo] ?? widget.config.grupo,
                style: tema.textTheme.titleMedium),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Frete grátis ativo'),
              value: _ativo,
              onChanged: (v) => setState(() => _ativo = v),
            ),
            TextField(
              controller: _valor,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Valor mínimo de compra (R\$)',
                helperText: 'Obrigatório quando ativo.',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tem duração?'),
              subtitle: const Text('Desligado = sem prazo.'),
              value: _comDuracao,
              onChanged: (v) => setState(() => _comDuracao = v),
            ),
            if (_comDuracao)
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _escolher(true),
                    icon: const Icon(Icons.event),
                    label: Text('Início: ${_fmt(_inicio)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _escolher(false),
                    icon: const Icon(Icons.event),
                    label: Text('Fim: ${_fmt(_fim)}'),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: widget.salvando
                  ? null
                  : () => widget.onSalvar(ConfiguracaoFreteGratis(
                        grupo: widget.config.grupo,
                        ativo: _ativo,
                        valorMinimo: double.tryParse(
                            _valor.text.trim().replaceAll(',', '.')),
                        dataInicio: _comDuracao ? _inicio : null,
                        dataFim: _comDuracao ? _fim : null,
                      )),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
