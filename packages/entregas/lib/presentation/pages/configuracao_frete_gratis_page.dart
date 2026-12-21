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
  late bool _percentual = widget.config.percentualFrete;
  late final _valor = _ctrl(widget.config.valorMinimo, 2);
  late final _pct = _ctrl(widget.config.percentual, 2);
  late final _altura = _ctrl(widget.config.volumeAltura, 1);
  late final _largura = _ctrl(widget.config.volumeLargura, 1);
  late final _comprimento = _ctrl(widget.config.volumeComprimento, 1);
  late final _peso = _ctrl(widget.config.volumePeso, 3);
  final _cep = TextEditingController();

  bool get _ecommerce => widget.config.grupo == 'ecommerce_ia';

  static TextEditingController _ctrl(double? v, int casas) =>
      TextEditingController(
        text: v == null
            ? ''
            : v
                .toStringAsFixed(casas)
                .replaceAll(RegExp(r'\.?0+$'), '')
                .replaceAll('.', ','),
      );

  static double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [_valor, _pct, _altura, _largura, _comprimento, _peso, _cep]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _campo(TextEditingController c, String rotulo, {String? ajuda}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          decoration: InputDecoration(
            labelText: rotulo,
            helperText: ajuda,
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  Widget _simulador(FreteGratisState st) {
    final a = st.simulacao;
    final String? texto = st.erroSimulacao ??
        (a == null
            ? null
            : a.ativo && a.valorMinimo != null
                ? 'Frete de referência R\$ ${_brl(a.freteReferencia)}, '
                    'mínimo para frete grátis R\$ ${_brl(a.valorMinimo)}'
                    '${a.cidade != null ? ' em ${a.cidade}/${a.uf}' : ''}.'
                : a.motivo ?? 'Frete grátis indisponível para este CEP.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text('Simular por CEP', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(
          controller: _cep,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
            LengthLimitingTextInputFormatter(9),
          ],
          decoration: const InputDecoration(
            labelText: 'CEP',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: OutlinedButton(
            onPressed: st.simulando
                ? null
                : () => context
                    .read<FreteGratisBloc>()
                    .add(FreteGratisSimulou(_cep.text)),
            child: Text(st.simulando ? 'Simulando...' : 'Simular'),
          ),
        ),
        if (texto != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(texto,
                style: st.erroSimulacao != null
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null),
          ),
      ],
    );
  }

  static String _brl(double? v) =>
      (v ?? 0).toStringAsFixed(2).replaceAll('.', ',');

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
            if (_ecommerce) ...[
              const Text('Como calcular o mínimo'),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Valor fixo')),
                    ButtonSegment(
                        value: true, label: Text('% do frete da região')),
                  ],
                  selected: {_percentual},
                  onSelectionChanged: (v) =>
                      setState(() => _percentual = v.first),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_ecommerce && _percentual) ...[
              _campo(_pct, 'Percentual do frete (%)',
                  ajuda: 'Ex.: com 10%, se o frete da região é R\$ 90, '
                      'o frete grátis começa em R\$ 900'),
              Text('Volume de referência',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _campo(_altura, 'Altura (cm)'),
              _campo(_largura, 'Largura (cm)'),
              _campo(_comprimento, 'Comprimento (cm)'),
              _campo(_peso, 'Peso (kg)'),
            ],
            _campo(
              _valor,
              _ecommerce && _percentual
                  ? 'Valor mínimo (piso global) (R\$)'
                  : 'Valor mínimo de compra (R\$)',
              ajuda: _ecommerce && _percentual
                  ? 'Vale em qualquer região; o site usa o maior entre ele e '
                      'o cálculo por percentual.'
                  : 'Obrigatório quando ativo.',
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
                        valorMinimo: _num(_valor),
                        modo: _percentual ? 'percentual_frete' : 'valor_fixo',
                        percentual: _percentual ? _num(_pct) : null,
                        volumeAltura: _percentual ? _num(_altura) : null,
                        volumeLargura: _percentual ? _num(_largura) : null,
                        volumeComprimento:
                            _percentual ? _num(_comprimento) : null,
                        volumePeso: _percentual ? _num(_peso) : null,
                        dataInicio: _comDuracao ? _inicio : null,
                        dataFim: _comDuracao ? _fim : null,
                      )),
              child: const Text('Salvar'),
            ),
            if (_ecommerce && widget.config.percentualFrete)
              BlocBuilder<FreteGratisBloc, FreteGratisState>(
                builder: (_, st) => _simulador(st),
              ),
          ],
        ),
      ),
    );
  }
}
