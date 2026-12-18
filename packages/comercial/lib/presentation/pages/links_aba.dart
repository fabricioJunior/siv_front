import 'package:comercial/models.dart';
import 'package:comercial/presentation.dart';
import 'package:core/bloc.dart';
import 'package:core/presentation.dart';
import 'package:core/tema.dart';
import 'package:flutter/material.dart';

/// Página de links do site (`/links`, estilo Linktree): botões com título,
/// destino e ícone, na ordem em que aparecem. Edita em rascunho e publica de
/// uma vez. O [EcommerceLinksCubit] vem do contexto.
class LinksAba extends StatelessWidget {
  final int? canalId;

  const LinksAba({super.key, required this.canalId});

  String _hora(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final mobile =
        MediaQuery.sizeOf(context).width < SivDimensoes.breakpointMenuDrawer;
    final cores = context.sivColors;
    final textos = context.sivTextos;
    final cubit = context.read<EcommerceLinksCubit>();

    return BlocConsumer<EcommerceLinksCubit, EcommerceLinksState>(
      listenWhen: (a, b) => a.erro != b.erro,
      listener: (context, state) {
        if (state.erro?.isNotEmpty == true &&
            state.step != EcommerceLinksStep.falha) {
          SivAviso.mostrar(context,
              mensagem: state.erro!, tipo: SivAvisoTipo.falha);
        }
      },
      builder: (context, state) {
        if (canalId == null) {
          return Center(
            child: Text('Nenhum canal cadastrado.', style: textos.apoio),
          );
        }
        if (state.step == EcommerceLinksStep.inicial ||
            state.step == EcommerceLinksStep.carregando) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (state.step == EcommerceLinksStep.falha) {
          return Center(
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(state.erro ?? 'Falha ao carregar.'),
              onPressed: () => cubit.carregar(canalId!),
            ),
          );
        }

        final n = state.temAlteracao ? 1 : 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: mobile
                    ? 16
                    : SivDimensoes.paddingBarraTituloHorizontal,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Botões da página de links do site, na ordem em que aparecem. '
                      'Arraste para reordenar.',
                      style: textos.apoio,
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    key: const Key('links-adicionar'),
                    icon: const Icon(SivIcones.adicionar,
                        size: SivIcones.tamanhoBotao),
                    label: const Text('Adicionar link'),
                    onPressed: () => _editar(context, cubit),
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.links.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhum link. Sem links, o site mostra só o botão "Conhecer a loja".',
                        style: textos.apoio,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ReorderableListView.builder(
                      key: const Key('links-lista'),
                      padding: EdgeInsets.symmetric(
                        horizontal: mobile
                            ? 8
                            : SivDimensoes.paddingBarraTituloHorizontal,
                      ),
                      buildDefaultDragHandles: false,
                      itemCount: state.links.length,
                      onReorder: cubit.mover,
                      itemBuilder: (context, i) {
                        final link = state.links[i];
                        return ListTile(
                          key: ValueKey('link-$i-${link.titulo}-${link.url}'),
                          leading: ReorderableDragStartListener(
                            index: i,
                            child: const Icon(SivIcones.alcaArrastar),
                          ),
                          title: Row(
                            children: [
                              Icon(
                                SivIcones.linksSite[link.icone] ??
                                    SivIcones.link,
                                size: SivIcones.tamanhoLinha,
                                color: link.ativo
                                    ? cores.tinta
                                    : cores.tinta.withValues(alpha: 0.4),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  link.titulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: link.ativo
                                      ? textos.corpo
                                      : textos.apoio,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            link.ativo ? link.url : '${link.url} · oculto',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textos.apoio,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch.adaptive(
                                key: Key('link-ativo-$i'),
                                value: link.ativo,
                                onChanged: (_) => cubit.alternarAtivo(i),
                              ),
                              IconButton(
                                tooltip: 'Editar',
                                icon: const Icon(SivIcones.editar,
                                    size: SivIcones.tamanhoLinha),
                                onPressed: () =>
                                    _editar(context, cubit, indice: i, atual: link),
                              ),
                              IconButton(
                                tooltip: 'Remover',
                                icon: const Icon(SivIcones.remover,
                                    size: SivIcones.tamanhoLinha),
                                onPressed: () => cubit.remover(i),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            SivRodapeAcoes(
              key: const Key('links-status'),
              mobile: mobile,
              status: n > 0
                  ? 'Alterações não publicadas'
                  : state.publicadoEm != null
                      ? 'Publicado no site às ${_hora(state.publicadoEm!)}'
                      : 'Tudo publicado. O site está igual a esta tela.',
              corStatus: n > 0 ? cores.atencao : cores.aco,
              secundaria: TextButton(
                key: const Key('links-descartar'),
                onPressed: n == 0 || state.publicando ? null : cubit.descartar,
                child: const Text('Descartar'),
              ),
              primaria: FilledButton(
                key: const Key('links-publicar'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                ),
                onPressed: n == 0 || state.publicando ? null : cubit.publicar,
                child: state.publicando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator.adaptive(strokeWidth: 2),
                      )
                    : Text(mobile ? 'PUBLICAR NO SITE' : 'Publicar no site'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _editar(
    BuildContext context,
    EcommerceLinksCubit cubit, {
    int? indice,
    EcommerceLink? atual,
  }) =>
      showDialog<void>(
        context: context,
        builder: (_) => _LinkDialogo(
          atual: atual,
          onSalvar: (l) => cubit.salvarLink(l, indice: indice),
        ),
      );
}

class _LinkDialogo extends StatefulWidget {
  final EcommerceLink? atual;
  final ValueChanged<EcommerceLink> onSalvar;

  const _LinkDialogo({required this.atual, required this.onSalvar});

  @override
  State<_LinkDialogo> createState() => _LinkDialogoState();
}

class _LinkDialogoState extends State<_LinkDialogo> {
  final _form = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.atual?.titulo);
  late final _url = TextEditingController(text: widget.atual?.url);
  late String _icone = widget.atual?.icone ?? 'link';

  @override
  void dispose() {
    _titulo.dispose();
    _url.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (!_form.currentState!.validate()) return;
    widget.onSalvar(EcommerceLink(
      titulo: _titulo.text.trim(),
      url: _url.text.trim(),
      icone: _icone,
      ativo: widget.atual?.ativo ?? true,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.atual == null ? 'Novo link' : 'Editar link'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('link-titulo'),
                  controller: _titulo,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Texto do botão'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Informe o texto' : null,
                ),
                TextFormField(
                  key: const Key('link-url'),
                  controller: _url,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Link de destino',
                    helperText:
                        'https://…, mailto:, tel: ou /loja (página do próprio site)',
                    helperMaxLines: 2,
                  ),
                  validator: (v) => EcommerceLink.urlValida(v ?? '')
                      ? null
                      : 'Link inválido',
                ),
                const SizedBox(height: 16),
                const Text('Ícone'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in SivIcones.linksSite.entries)
                      ChoiceChip(
                        key: Key('link-icone-${e.key}'),
                        label: Icon(e.value, size: SivIcones.tamanhoLinha),
                        tooltip: e.key,
                        selected: _icone == e.key,
                        onSelected: (_) => setState(() => _icone = e.key),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('link-salvar'),
          onPressed: _confirmar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
