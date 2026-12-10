import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../http/responses.dart';
import '../http/services.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../layout/shell.dart';
import 'page_base.dart';

/// `/sitemap.xml`: every public page in both languages, each with its
/// alternates (hreflang) so search engines link the translations.
class SitemapPage extends GatewayPage {
  const SitemapPage({super.key}) : super(locale: AppLocale.fallback);

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final base = Services.of(context).config.publicBaseUrl;
    final groups = <Map<AppLocale, String>>[
      Shell.samePath(SitePaths.home),
      Shell.samePath(SitePaths.blog),
      Shell.samePath(SitePaths.shop),
    ];
    final productsByLocale = {for (final l in AppLocale.values) l: await gateway.products(l)};
    for (final product in productsByLocale[AppLocale.fallback]!) {
      groups.add({
        for (final l in AppLocale.values)
          l: SitePaths.product(l, productsByLocale[l]!.firstWhere((p) => p.id == product.id).slug),
      });
    }
    for (final post in await gateway.posts(AppLocale.fallback)) {
      final full = await gateway.post(post.slug, AppLocale.fallback);
      groups.add({
        AppLocale.pl: SitePaths.post(AppLocale.pl, full.alternates.pl),
        AppLocale.en: SitePaths.post(AppLocale.en, full.alternates.en),
      });
    }
    context.setHeader('Content-Type', 'application/xml; charset=utf-8');
    context.cachePublicly(maxAgeSeconds: 3600);
    context.setStatusCode(200, responseBody: renderSitemap(groups, base));
    return const Component.empty();
  }
}

String renderSitemap(List<Map<AppLocale, String>> groups, String baseUrl) {
  final out = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="utf-8"?>')
    ..writeln(
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    );
  for (final group in groups) {
    for (final path in group.values) {
      out
        ..writeln('  <url>')
        ..writeln('    <loc>${_xml('$baseUrl$path')}</loc>');
      for (final MapEntry(key: l, value: alt) in group.entries) {
        out.writeln('    <xhtml:link rel="alternate" hreflang="${l.name}" href="${_xml('$baseUrl$alt')}"/>');
      }
      out.writeln('  </url>');
    }
  }
  out.writeln('</urlset>');
  return out.toString();
}

String _xml(String text) =>
    text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
