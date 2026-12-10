import 'dart:convert';

import 'package:jaspr/server.dart';
import 'package:qi_jaspr/main.server.options.dart';
import 'package:qi_jaspr/src/config/config.dart';
import 'package:qi_jaspr/src/site.dart';

import 'fake_gateway.dart';

final testConfig = AppConfig(gatewayUrl: Uri.parse('http://gateway.test'), publicBaseUrl: 'https://example.test');

bool _initialized = false;

/// One server-rendered response of the site.
class Rendered {
  Rendered(this.statusCode, this.body, this.headers);

  final int statusCode;
  final String body;
  final Map<String, List<String>> headers;

  String? header(String name) => headers[name.toLowerCase()]?.join(',');
}

/// Renders [path] like the server would, with the request [headers] the
/// browser sent. `testServer` from jaspr_test cannot send headers, so the
/// tests call `renderComponent` directly.
Future<Rendered> render(String path, {Map<String, String> headers = const {}, FakeGateway? gateway}) async {
  if (!_initialized) {
    Jaspr.initializeApp(options: defaultServerOptions);
    _initialized = true;
  }
  final fake = gateway ?? FakeGateway();
  final result = await renderComponent(
    site(config: testConfig, httpClient: fake.client),
    request: Request('GET', Uri.parse('https://example.test$path'), headers: headers),
  );
  final body = utf8.decode(result.body);
  final lowerHeaders = {for (final e in result.headers.entries) e.key.toLowerCase(): e.value};
  return Rendered(result.statusCode, body, lowerHeaders);
}
