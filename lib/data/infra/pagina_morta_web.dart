import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Sinal deixado por `web/index.html` quando a página anterior foi morta pelo navegador sem aviso.
Map<String, dynamic>? lerPaginaMorta() {
  final bruto = globalContext
      .getProperty<JSString?>('__sivPaginaMorta'.toJS)
      ?.toDart;
  return bruto == null ? null : jsonDecode(bruto) as Map<String, dynamic>;
}
