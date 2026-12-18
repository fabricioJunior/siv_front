import 'package:comercial/models.dart';
import 'package:comercial/use_cases.dart';
import 'package:core/bloc.dart';
import 'package:core/equals.dart';
import 'package:core/remote_data_sourcers.dart' show mensagemDeErroApi;
import 'package:flutter/foundation.dart' show listEquals;

enum EcommerceLinksStep { inicial, carregando, pronto, falha }

class EcommerceLinksState extends Equatable {
  final EcommerceLinksStep step;
  final int? ecommerceId;

  /// Rascunho (o que está na tela).
  final List<EcommerceLink> links;

  /// Versão no site.
  final List<EcommerceLink> publicados;
  final bool publicando;
  final DateTime? publicadoEm;
  final String? erro;

  const EcommerceLinksState({
    this.step = EcommerceLinksStep.inicial,
    this.ecommerceId,
    this.links = const [],
    this.publicados = const [],
    this.publicando = false,
    this.publicadoEm,
    this.erro,
  });

  bool get temAlteracao => !listEquals(links, publicados);

  EcommerceLinksState copyWith({
    EcommerceLinksStep? step,
    int? ecommerceId,
    List<EcommerceLink>? links,
    List<EcommerceLink>? publicados,
    bool? publicando,
    DateTime? publicadoEm,
    bool limparPublicadoEm = false,
    String? erro,
  }) =>
      EcommerceLinksState(
        step: step ?? this.step,
        ecommerceId: ecommerceId ?? this.ecommerceId,
        links: links ?? this.links,
        publicados: publicados ?? this.publicados,
        publicando: publicando ?? this.publicando,
        publicadoEm: limparPublicadoEm ? null : publicadoEm ?? this.publicadoEm,
        erro: erro,
      );

  @override
  List<Object?> get props =>
      [step, ecommerceId, links, publicados, publicando, publicadoEm, erro];
}

/// Página de links do site (estilo Linktree): lista editável em memória e um
/// único [publicar] que substitui o conjunto no backend.
class EcommerceLinksCubit extends Cubit<EcommerceLinksState> {
  final RecuperarLinksEcommerce _recuperar;
  final SalvarLinksEcommerce _salvar;

  EcommerceLinksCubit(this._recuperar, this._salvar)
      : super(const EcommerceLinksState());

  Future<void> carregar(int ecommerceId) async {
    emit(EcommerceLinksState(
      step: EcommerceLinksStep.carregando,
      ecommerceId: ecommerceId,
    ));
    try {
      final links = await _recuperar(ecommerceId);
      emit(EcommerceLinksState(
        step: EcommerceLinksStep.pronto,
        ecommerceId: ecommerceId,
        links: links,
        publicados: links,
      ));
    } catch (e, s) {
      emit(EcommerceLinksState(
        step: EcommerceLinksStep.falha,
        ecommerceId: ecommerceId,
        erro: mensagemDeErroApi(e, 'Falha ao carregar os links.'),
      ));
      addError(e, s);
    }
  }

  /// [indice] null = novo link no fim.
  void salvarLink(EcommerceLink link, {int? indice}) {
    final novos = [...state.links];
    if (indice == null) {
      novos.add(link);
    } else {
      novos[indice] = link;
    }
    emit(state.copyWith(links: novos, limparPublicadoEm: true));
  }

  void remover(int indice) => emit(state.copyWith(
        links: [...state.links]..removeAt(indice),
        limparPublicadoEm: true,
      ));

  /// Mesma convenção do [ReorderableListView]: [novoIndice] vem antes da remoção.
  void mover(int antigo, int novoIndice) {
    final novos = [...state.links];
    if (novoIndice > antigo) novoIndice -= 1;
    novos.insert(novoIndice, novos.removeAt(antigo));
    emit(state.copyWith(links: novos, limparPublicadoEm: true));
  }

  void alternarAtivo(int indice) {
    final novos = [...state.links];
    novos[indice] = novos[indice].copyWith(ativo: !novos[indice].ativo);
    emit(state.copyWith(links: novos, limparPublicadoEm: true));
  }

  void descartar() =>
      emit(state.copyWith(links: state.publicados, limparPublicadoEm: true));

  Future<void> publicar() async {
    final id = state.ecommerceId;
    if (id == null || state.publicando || !state.temAlteracao) return;
    emit(state.copyWith(publicando: true));
    try {
      await _salvar(id, state.links);
      emit(state.copyWith(
        publicando: false,
        publicados: state.links,
        publicadoEm: DateTime.now(),
      ));
    } catch (e, s) {
      emit(state.copyWith(
        publicando: false,
        erro: mensagemDeErroApi(e, 'Falha ao publicar os links.'),
      ));
      addError(e, s);
    }
  }
}
