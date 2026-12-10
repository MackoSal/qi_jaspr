/// Settings of the site, read once at start from environment variables.
class AppConfig {
  const AppConfig({required this.gatewayUrl, required this.publicBaseUrl});

  /// Where the server reaches the gateway, e.g. `http://gateway:8080`.
  /// Not visible to browsers: they call `/api/...` on the site's own origin.
  final Uri gatewayUrl;

  /// The public address of the site without a trailing slash, e.g.
  /// `https://example.com`. Used for canonical and hreflang links and feeds.
  final String publicBaseUrl;

  static const variables = {
    'GATEWAY_URL': 'URL of the gateway as seen from this server, e.g. http://localhost:8000',
    'PUBLIC_BASE_URL': 'public URL of the site, e.g. http://localhost:8080',
  };

  /// Reads the settings. Throws [ConfigException] that names every missing or
  /// invalid variable at once, so a misconfigured start fails in one go.
  factory AppConfig.fromEnvironment(Map<String, String> env) {
    final problems = <String>[];
    Uri? parse(String name) {
      final raw = env[name]?.trim() ?? '';
      if (raw.isEmpty) {
        problems.add('$name is not set (${variables[name]})');
        return null;
      }
      final uri = Uri.tryParse(raw);
      if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
        problems.add('$name is not an absolute URL: "$raw"');
        return null;
      }
      return uri;
    }

    final gateway = parse('GATEWAY_URL');
    final public = parse('PUBLIC_BASE_URL');
    if (problems.isNotEmpty) throw ConfigException(problems);
    final base = public.toString();
    return AppConfig(
      gatewayUrl: gateway!,
      publicBaseUrl: base.endsWith('/') ? base.substring(0, base.length - 1) : base,
    );
  }
}

class ConfigException implements Exception {
  const ConfigException(this.problems);
  final List<String> problems;

  @override
  String toString() => 'Invalid configuration:\n${problems.map((p) => '  - $p').join('\n')}';
}
