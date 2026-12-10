import 'dart:io';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../http/responses.dart';
import '../http/services.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../i18n/strings.dart';
import '../layout/shell.dart';

/// A page that loads its data from the gateway before it is rendered.
///
/// Gateway errors become proper responses: 404 renders the not-found page,
/// 401 redirects to the login page (and back here after signing in), and
/// anything else renders a 503 page instead of a stack trace.
abstract class GatewayPage extends AsyncStatelessComponent {
  const GatewayPage({required this.locale, super.key});

  final AppLocale locale;

  Strings get strings => Strings.of(locale);

  Future<Component> load(BuildContext context, GatewayClient gateway);

  @override
  Future<Component> build(BuildContext context) async {
    final gateway = Services.of(context).gatewayFor(context);
    try {
      return await load(context, gateway);
    } on ApiException catch (e) {
      return switch (e.statusCode) {
        404 => NotFoundPage(locale: locale),
        401 => context.redirectTo(SitePaths.login(locale, next: context.url)),
        _ => _unavailable(e),
      };
    } on FormatException catch (e) {
      return _unavailable(e);
    }
  }

  Component _unavailable(Object error) {
    stderr.writeln('[gateway] $runtimeType: $error');
    return UnavailablePage(locale: locale);
  }
}

class NotFoundPage extends StatelessComponent {
  const NotFoundPage({required this.locale, super.key});

  final AppLocale locale;

  @override
  Component build(BuildContext context) {
    context.setStatusCode(404);
    context.cacheNothing();
    final strings = Strings.of(locale);
    return Shell(
      locale: locale,
      title: strings.notFoundTitle,
      alternates: const {},
      indexable: false,
      child: section(id: 'not-found', [
        h1([.text(strings.notFoundTitle)]),
        p([.text(strings.notFoundBody)]),
        a(href: SitePaths.home(locale), [.text(strings.navHome)]),
      ]),
    );
  }
}

class UnavailablePage extends StatelessComponent {
  const UnavailablePage({required this.locale, super.key});

  final AppLocale locale;

  @override
  Component build(BuildContext context) {
    context.setStatusCode(503);
    context.setHeader('Retry-After', '30');
    context.cacheNothing();
    final strings = Strings.of(locale);
    return Shell(
      locale: locale,
      title: strings.unavailableTitle,
      alternates: const {},
      indexable: false,
      child: section(id: 'unavailable', [
        h1([.text(strings.unavailableTitle)]),
        p([.text(strings.unavailableBody)]),
      ]),
    );
  }
}
