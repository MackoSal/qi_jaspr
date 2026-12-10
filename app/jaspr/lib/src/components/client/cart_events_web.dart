import 'dart:js_interop';

import 'package:universal_web/web.dart' as web;

const _eventName = 'qi:cart-count';

void publishCartCount(int count) {
  web.window.dispatchEvent(web.CustomEvent(_eventName, web.CustomEventInit(detail: count.toJS)));
}

/// Returns a function that stops listening.
void Function() onCartCount(void Function(int count) listener) {
  final callback = ((web.Event event) {
    final detail = (event as web.CustomEvent).detail;
    if (detail.isA<JSNumber>()) listener((detail as JSNumber).toDartInt);
  }).toJS;
  web.window.addEventListener(_eventName, callback);
  return () => web.window.removeEventListener(_eventName, callback);
}
