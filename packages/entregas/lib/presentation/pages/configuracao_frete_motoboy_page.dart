import 'package:core/bloc.dart';
import 'package:core/injecoes.dart';
import 'package:entregas/domain/models/frete_motoboy.dart';
import 'package:entregas/presentation/blocs/frete_motoboy_bloc/frete_motoboy_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _canais = {
  'balcao': 'Venda no balcão',
  'pedido': 'Pedidos',
  'ecommerce': 'E-commerce',
};

double _num(String t) => double.tryParse(t.trim().replaceAll(',', '.')) ?? 0;

String _moeda(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

class ConfiguracaoFreteMotoboyPage extends StatefulWidget {
  const ConfiguracaoFreteMotoboyPage({super.key});

  @override
  State<ConfiguracaoFreteMotoboyPage> createState() =>
      _ConfiguracaoFreteMotoboyPageState();
}

class _ConfiguracaoFreteMotoboyPageState
    extends State<ConfiguracaoFreteMotoboyPage> {
  late final FreteMotoboyBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<FreteMotoboyBloc>()..add(FreteMotoboyIniciou());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FreteMotoboyBloc>.value(
      value: _bloc,
      child: BlocConsumer<FreteMotoboyBloc, FreteMotoboyState>(
        listenWhen: (a, b) => b.step == FreteMotoboyStep.falha,
        listener: (context, s) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.erro ?? 'Falha.'))),
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Frete por motoboy')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _editarTabela(context, null),
            icon: const Icon(Icons.add),
            label: const Text('Nova tabela'),
          ),
          body: state.step == FreteMotoboyStep.carregando
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    Text('Canais de venda',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final c in _canais.entries)
                      _seletorCanal(context, state, c.key, c.value),
                    const Divider(height: 32),
                    Text('Tabelas',
                        style: Theme.of(context).textTheme.titleMedium),
                    if (state.tabelas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Nenhuma tabela cadastrada.'),
                      ),
                    for (final t in state.tabelas) _tabela(context, t),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _seletorCanal(
      BuildContext context, FreteMotoboyState state, String canal, String rotulo) {
    final atual = state.tabelaDoCanal(canal);
    final existe = state.tabelas.any((t) => t.id == atual);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<int?>(
        key: ValueKey('$canal-$atual-${state.tabelas.length}'),
        initialValue: existe ? atual : null,
        decoration: InputDecoration(labelText: rotulo),
        items: [
          const DropdownMenuItem<int?>(value: null, child: Text('Sem motoboy')),
          for (final t in state.tabelas)
            DropdownMenuItem<int?>(value: t.id, child: Text(t.nome)),
        ],
        onChanged: (v) => context
            .read<FreteMotoboyBloc>()
            .add(FreteMotoboyCanalVinculado(canal, v)),
      ),
    );
  }

  Widget _tabela(BuildContext context, TabelaFreteMotoboy t) {
    final bloc = context.read<FreteMotoboyBloc>();
    return Card(
      child: ExpansionTile(
        title: Text(t.nome),
        subtitle: Text(
            '${t.ativo ? 'Ativa' : 'Inativa'} · retorno +${_moeda(t.adicionalRetorno)}'),
        children: [
          for (final l in t.linhas)
            ListTile(
              dense: true,
              title: Text('${l.nome} (${l.tipo})'),
              subtitle: Text([
                _moeda(l.valor),
                if (l.cidade != null) l.cidade!,
                if (l.locais.isNotEmpty) l.locais.join(', '),
                if (l.adicionalRetorno != null)
                  'retorno +${_moeda(l.adicionalRetorno!)}',
              ].join(' · ')),
              onTap: () => _editarLinha(context, t, l),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () =>
                    bloc.add(FreteMotoboyLinhaExcluida(t.id, l.id)),
              ),
            ),
          OverflowBar(
            children: [
              TextButton.icon(
                onPressed: () => _editarLinha(context, t, null),
                icon: const Icon(Icons.add),
                label: const Text('Valor'),
              ),
              TextButton.icon(
                onPressed: () => _editarTabela(context, t),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar'),
              ),
              TextButton.icon(
                onPressed: () => _confirmarExclusao(context, t),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Excluir'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context, TabelaFreteMotoboy t) async {
    final bloc = context.read<FreteMotoboyBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Excluir "${t.nome}"?'),
        content: const Text('Apaga também os valores e vínculos de canal.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) bloc.add(FreteMotoboyTabelaExcluida(t.id));
  }

  Future<void> _editarTabela(BuildContext context, TabelaFreteMotoboy? t) async {
    final bloc = context.read<FreteMotoboyBloc>();
    final nome = TextEditingController(text: t?.nome ?? '');
    final retorno = TextEditingController(
        text: t == null ? '0' : t.adicionalRetorno.toString());
    var ativo = t?.ativo ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(t == null ? 'Nova tabela' : 'Editar tabela'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nome, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
              controller: retorno,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: const InputDecoration(labelText: 'Adicional de retorno (R\$)'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ativa'),
              value: ativo,
              onChanged: (v) => setS(() => ativo = v),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (ok != true || nome.text.trim().isEmpty) return;
    bloc.add(FreteMotoboyTabelaSalva(
      id: t?.id,
      nome: nome.text.trim(),
      ativo: ativo,
      adicionalRetorno: _num(retorno.text),
    ));
  }

  Future<void> _editarLinha(
      BuildContext context, TabelaFreteMotoboy t, LinhaFreteMotoboy? l) async {
    final bloc = context.read<FreteMotoboyBloc>();
    var tipo = l?.tipo ?? 'bairro';
    final nome = TextEditingController(text: l?.nome ?? '');
    final cidade = TextEditingController(text: l?.cidade ?? '');
    final locais = TextEditingController(text: l?.locais.join(', ') ?? '');
    final valor = TextEditingController(text: l?.valor.toString() ?? '');
    final retorno =
        TextEditingController(text: l?.adicionalRetorno?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(l == null ? 'Novo valor' : 'Editar valor'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: tipo,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: 'bairro', child: Text('Bairro')),
                  DropdownMenuItem(value: 'cidade', child: Text('Cidade')),
                  DropdownMenuItem(value: 'regiao', child: Text('Região')),
                ],
                onChanged: (v) => setS(() => tipo = v ?? tipo),
              ),
              TextField(controller: nome, decoration: const InputDecoration(labelText: 'Nome')),
              if (tipo == 'bairro')
                TextField(
                    controller: cidade,
                    decoration: const InputDecoration(labelText: 'Cidade (opcional)')),
              if (tipo == 'regiao')
                TextField(
                    controller: locais,
                    decoration: const InputDecoration(
                        labelText: 'Locais (separados por vírgula)')),
              TextField(
                controller: valor,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              ),
              TextField(
                controller: retorno,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: const InputDecoration(
                    labelText: 'Adicional de retorno (opcional)'),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (ok != true || nome.text.trim().isEmpty || valor.text.trim().isEmpty) return;
    bloc.add(FreteMotoboyLinhaSalva(
      t.id,
      linhaId: l?.id,
      {
        'tipo': tipo,
        'nome': nome.text.trim(),
        if (tipo == 'bairro' && cidade.text.trim().isNotEmpty)
          'cidade': cidade.text.trim(),
        if (tipo == 'regiao')
          'locais': locais.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
        'valor': _num(valor.text),
        if (retorno.text.trim().isNotEmpty) 'adicionalRetorno': _num(retorno.text),
      },
    ));
  }
}
