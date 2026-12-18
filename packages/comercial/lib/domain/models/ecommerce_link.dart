/// Botão da página de links do site (estilo Linktree). A posição na lista é a ordem.
class EcommerceLink {
  final String titulo;

  /// http(s)://, mailto:, tel: ou caminho interno do site iniciado por "/".
  final String url;

  /// Chave de `SivIcones.linksSite`; null = ícone genérico.
  final String? icone;
  final bool ativo;

  const EcommerceLink({
    required this.titulo,
    required this.url,
    this.icone,
    this.ativo = true,
  });

  EcommerceLink copyWith({
    String? titulo,
    String? url,
    String? icone,
    bool? ativo,
  }) =>
      EcommerceLink(
        titulo: titulo ?? this.titulo,
        url: url ?? this.url,
        icone: icone ?? this.icone,
        ativo: ativo ?? this.ativo,
      );

  /// Mesma regra do backend (`update-links.dto.ts`).
  static final _urlValida = RegExp(r'^(https?://\S+|mailto:\S+|tel:\S+|/\S*)$');

  static bool urlValida(String url) => _urlValida.hasMatch(url.trim());

  @override
  bool operator ==(Object other) =>
      other is EcommerceLink &&
      other.titulo == titulo &&
      other.url == url &&
      other.icone == icone &&
      other.ativo == ativo;

  @override
  int get hashCode => Object.hash(titulo, url, icone, ativo);
}
