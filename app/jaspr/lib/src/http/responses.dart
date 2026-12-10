import 'package:jaspr/server.dart';

/// HTTP details of a server-rendered response.
extension ResponseControl on BuildContext {
  /// For pages that look the same for every visitor. Personal parts (the cart
  /// badge) are `@client` islands, so these pages can be cached by a proxy.
  void cachePublicly({int maxAgeSeconds = 60}) => setHeader('Cache-Control', 'public, max-age=$maxAgeSeconds');

  /// For pages with personal data: never stored by the browser or a proxy.
  void cacheNothing() => setHeader('Cache-Control', 'private, no-store');

  /// Ends the response with a redirect. Return the result from `build`.
  Component redirectTo(String location, {int status = 303}) {
    setHeader('Location', location);
    setStatusCode(status);
    cacheNothing();
    return const Component.empty();
  }
}
