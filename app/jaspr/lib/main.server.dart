/// The entrypoint for the **server**: renders every page on request.
///
/// Configuration comes from environment variables, or from
/// `--dart-define-server` when started from VS Code (see [AppConfig]); a missing
/// setting stops the start with a list of everything that is missing.
library;

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:jaspr/server.dart';

import 'main.server.options.dart';
import 'src/config/config.dart';
import 'src/site.dart';

void main() {
  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment(Platform.environment, defines: AppConfig.compiledDefines);
  } on ConfigException catch (e) {
    stderr.writeln(e);
    exit(78); // EX_CONFIG
  }

  Jaspr.initializeApp(options: defaultServerOptions);

  runApp(site(config: config, httpClient: http.Client()));
}
