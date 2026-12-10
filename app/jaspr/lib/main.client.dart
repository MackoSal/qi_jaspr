/// The entrypoint for the **client**: hydrates the `@client` islands
/// (cart badge, add-to-cart form) found in the server-rendered HTML.
library;

import 'package:jaspr/client.dart';

import 'main.client.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultClientOptions);
  runApp(const ClientApp());
}
