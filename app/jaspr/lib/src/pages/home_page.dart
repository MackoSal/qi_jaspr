import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../components/markdown.dart';
import '../http/responses.dart';
import '../i18n/paths.dart';
import '../layout/shell.dart';
import '../theme/tokens.g.dart';
import 'page_base.dart';

class HomePage extends GatewayPage {
  const HomePage({required super.locale, super.key});

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final page = await gateway.homePage(locale);
    context.cachePublicly();
    return Shell(
      locale: locale,
      title: strings.siteName,
      description: page.lead,
      alternates: Shell.samePath(SitePaths.home),
      child: div(classes: 'home', [
        section(classes: 'hero', [
          h1(id: 'page-title', [.text(page.title)]),
          p(classes: 'lead', [.text(page.lead)]),
          div(classes: 'hero-links', [
            a(classes: 'button', href: SitePaths.shop(locale), [.text(strings.navShop)]),
            a(href: SitePaths.blog(locale), [.text(strings.navBlog)]),
          ]),
        ]),
        div(classes: 'home-sections', [
          for (final s in page.sections)
            section(classes: 'notice', [
              h2([.text(s.title)]),
              Markdown(s.bodyMd),
            ]),
        ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.home', [
      css('.lead').styles(color: Tokens.colorMuted, fontSize: 1.25.rem),
      css('.hero-links').styles(display: Display.flex, alignItems: AlignItems.center, gap: Gap.all(Tokens.space4)),
      css('.home-sections').styles(
        display: Display.grid,
        margin: Margin.only(top: Tokens.space5),
        gap: Gap.all(Tokens.space4),
        raw: {'grid-template-columns': 'repeat(auto-fit, minmax(16rem, 1fr))'},
      ),
    ]),
  ];
}
