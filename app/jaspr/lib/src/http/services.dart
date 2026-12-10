import 'package:http/http.dart' as http;
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../config/config.dart';

/// Server-side dependencies of the pages, provided once at the root of the tree.
class Services extends InheritedComponent {
  const Services({required this.config, required this.httpClient, required super.child, super.key});

  final AppConfig config;
  final http.Client httpClient;

  static Services of(BuildContext context) {
    final services = context.dependOnInheritedComponentOfExactType<Services>();
    assert(services != null, 'No Services above this component.');
    return services!;
  }

  /// A gateway client that forwards the current request's cookies and language.
  GatewayClient gatewayFor(BuildContext context) {
    final forwarded = <String, String>{};
    for (final name in GatewayClient.forwardedHeaderNames) {
      final value = context.headers[name];
      if (value != null && value.isNotEmpty) forwarded[name] = value;
    }
    return GatewayClient(baseUrl: config.gatewayUrl, httpClient: httpClient, forwardHeaders: forwarded);
  }

  @override
  bool updateShouldNotify(Services oldComponent) =>
      config != oldComponent.config || httpClient != oldComponent.httpClient;
}
