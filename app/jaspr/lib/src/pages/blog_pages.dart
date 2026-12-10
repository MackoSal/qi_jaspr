import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../api/models.dart';
import '../components/markdown.dart';
import '../http/responses.dart';
import '../http/services.dart';
import '../i18n/format.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../i18n/strings.dart';
import '../layout/shell.dart';
import '../theme/tokens.g.dart';
import 'page_base.dart';

class BlogIndexPage extends GatewayPage {
  const BlogIndexPage({required super.locale, super.key});

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final posts = await gateway.posts(locale);
    context.cachePublicly();
    final base = Services.of(context).config.publicBaseUrl;
    return Shell(
      locale: locale,
      title: strings.blogTitle,
      description: strings.blogDescription,
      alternates: Shell.samePath(SitePaths.blog),
      child: Component.fragment([
        Document.head(
          children: [
            link(
              rel: 'alternate',
              href: '$base${SitePaths.blogFeed(locale)}',
              type: 'application/atom+xml',
              attributes: {'title': strings.blogTitle},
            ),
          ],
        ),
        h1(id: 'page-title', [.text(strings.blogTitle)]),
        p(classes: 'muted', [.text(strings.blogDescription)]),
        div(classes: 'post-list', [
          for (final post in posts)
            article(classes: 'post-card notice', [
              h2([
                a(href: SitePaths.post(locale, post.slug), [.text(post.title)]),
              ]),
              p(classes: 'muted', [.text(strings.postByline(post.author, formatDate(post.publishedAt, locale)))]),
              p([.text(post.excerpt)]),
              a(href: SitePaths.post(locale, post.slug), [.text(strings.readMore)]),
            ]),
        ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.post-list').styles(display: Display.grid, gap: Gap.all(Tokens.space4)),
  ];
}

class BlogPostPage extends GatewayPage {
  const BlogPostPage({required super.locale, required this.slug, super.key});

  final String slug;

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final post = await gateway.post(slug, locale);
    context.cachePublicly();
    return Shell(
      locale: locale,
      title: post.summary.title,
      description: post.summary.excerpt,
      alternates: {
        AppLocale.pl: SitePaths.post(AppLocale.pl, post.alternates.pl),
        AppLocale.en: SitePaths.post(AppLocale.en, post.alternates.en),
      },
      child: article(classes: 'post', [
        h1(id: 'page-title', [.text(post.summary.title)]),
        p(classes: 'muted', [
          .text(strings.postByline(post.summary.author, formatDate(post.summary.publishedAt, locale))),
        ]),
        Markdown(post.bodyMd),
      ]),
    );
  }
}

/// The Atom feed of the blog in one language, at `/{lang}/blog/feed.xml`.
class BlogFeed extends GatewayPage {
  const BlogFeed({required super.locale, super.key});

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final posts = await gateway.posts(locale);
    final base = Services.of(context).config.publicBaseUrl;
    context.setHeader('Content-Type', 'application/atom+xml; charset=utf-8');
    context.cachePublicly(maxAgeSeconds: 300);
    context.setStatusCode(
      200,
      responseBody: renderAtomFeed(posts, locale: locale, baseUrl: base),
    );
    return const Component.empty();
  }
}

String renderAtomFeed(List<PostSummary> posts, {required AppLocale locale, required String baseUrl}) {
  final strings = Strings.of(locale);
  final updated = posts.isEmpty
      ? DateTime.utc(2000)
      : posts.map((post) => post.publishedAt).reduce((x, y) => x.isAfter(y) ? x : y);
  final out = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="utf-8"?>')
    ..writeln('<feed xmlns="http://www.w3.org/2005/Atom" xml:lang="${locale.name}">')
    ..writeln('  <title>${_xml('${strings.blogTitle} · ${strings.siteName}')}</title>')
    ..writeln('  <id>${_xml('$baseUrl${SitePaths.blog(locale)}')}</id>')
    ..writeln('  <link rel="alternate" href="${_xml('$baseUrl${SitePaths.blog(locale)}')}"/>')
    ..writeln('  <link rel="self" href="${_xml('$baseUrl${SitePaths.blogFeed(locale)}')}"/>')
    ..writeln('  <updated>${updated.toUtc().toIso8601String()}</updated>');
  for (final post in posts) {
    final url = '$baseUrl${SitePaths.post(locale, post.slug)}';
    out
      ..writeln('  <entry>')
      ..writeln('    <title>${_xml(post.title)}</title>')
      ..writeln('    <id>${_xml(url)}</id>')
      ..writeln('    <link rel="alternate" href="${_xml(url)}"/>')
      ..writeln('    <updated>${post.publishedAt.toUtc().toIso8601String()}</updated>')
      ..writeln('    <author><name>${_xml(post.author)}</name></author>')
      ..writeln('    <summary>${_xml(post.excerpt)}</summary>')
      ..writeln('  </entry>');
  }
  out.writeln('</feed>');
  return out.toString();
}

String _xml(String text) =>
    text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
