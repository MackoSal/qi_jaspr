import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Reads a fixture exported from the stub by `stub/tools/export_fixtures.py`.
String fixture(String name) => File('test/fixtures/$name.json').readAsStringSync();

Object? fixtureJson(String name) => jsonDecode(fixture(name));

/// A gateway that answers from the fixtures, like the stub would.
///
/// A request with the cookie `session=demo` is signed in; any other request
/// gets 401 on personal endpoints. [down] makes every call fail with 500.
class FakeGateway {
  FakeGateway({this.down = false});

  final bool down;

  /// Requests the site sent, for assertions on forwarded headers.
  final requests = <http.Request>[];

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    if (down) return _json('{"error":"down"}', 500);
    final lang = request.url.queryParameters['lang'] ?? 'pl';
    final signedIn = (request.headers['cookie'] ?? '').contains('session=demo');
    final path = request.url.path;
    switch (path) {
      case '/api/pages/home':
        return _json(fixture('home_$lang'));
      case '/api/products':
        return _json(fixture('products_$lang'));
      case '/api/posts':
        return _json(fixture('posts_$lang'));
      case '/api/products/herbata-zielona':
        return _json(fixture('product_pl'));
      case '/api/products/green-tea':
        return _json(fixture('product_en'));
      case '/api/products/kubek-na-zamowienie':
        return _json(fixture('product_made_to_order_pl'));
      case '/api/posts/czym-jest-glazura':
        return _json(fixture('post_pl'));
      case '/api/posts/what-is-a-glaze':
        return _json(fixture('post_en'));
      case '/api/cart':
        return _json(signedIn ? fixture('cart_pl') : fixture('cart_empty'));
      case '/api/me':
        return signedIn ? _json(fixture('me')) : _json(fixture('error_unauthorized'), 401);
      case '/api/orders':
        return signedIn ? _json(fixture('orders')) : _json(fixture('error_unauthorized'), 401);
      case '/api/orders/o-fixture':
        return signedIn ? _json(fixture('order_paid')) : _json(fixture('error_unauthorized'), 401);
    }
    if (path == '/api/posts/jak-parzyc-herbate') {
      // The sitemap asks for every post; answer the other seed post with the
      // Polish fixture, which is enough for its alternates.
      return _json(fixture('post_pl'));
    }
    return _json(fixture('error_not_found'), 404);
  });

  static http.Response _json(String body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(body), status, headers: {'content-type': 'application/json'});
}
