/// Tells every island on the page how many items the cart holds.
///
/// In the browser this is a `qi:cart-count` DOM event on `window`; on the
/// server (pre-rendering) both functions do nothing.
library;

export 'cart_events_stub.dart' if (dart.library.js_interop) 'cart_events_web.dart';
