import 'package:http/http.dart' as http;
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../app.dart';
import 'config/config.dart';
import 'http/services.dart';
import 'theme/styles.dart';

/// The whole site as one component: the HTML document (head, global styles,
/// client script) around the router. Used by `main.server.dart` and by the
/// tests, so tests render exactly what the server serves.
Component site({required AppConfig config, required http.Client httpClient}) => Document(
  head: [link(rel: 'icon', href: '/favicon.ico')],
  styles: globalStyles,
  body: Services(config: config, httpClient: httpClient, child: const App()),
);
