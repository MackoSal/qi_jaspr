import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../components/client/cart_badge.dart';
import '../http/services.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../i18n/strings.dart';
import '../theme/tokens.g.dart';

/// The frame of every page: `<html lang>`, SEO tags, header, and footer.
///
/// [alternates] maps each language to the path of this page in that language;
/// it feeds the hreflang links, the canonical link, and the language switcher.
class Shell extends StatelessComponent {
  const Shell({
    required this.locale,
    required this.title,
    required this.alternates,
    required this.child,
    this.description,
    this.indexable = true,
    super.key,
  });

  /// Paths of a page that exists in every language at the same path.
  static Map<AppLocale, String> samePath(String Function(AppLocale) path) => {
    for (final l in AppLocale.values) l: path(l),
  };

  final AppLocale locale;
  final String title;
  final String? description;
  final Map<AppLocale, String> alternates;
  final bool indexable;
  final Component child;

  @override
  Component build(BuildContext context) {
    final strings = Strings.of(locale);
    final base = Services.of(context).config.publicBaseUrl;
    final self = alternates[locale];
    final fullTitle = title == strings.siteName ? title : '$title · ${strings.siteName}';
    return Component.fragment([
      Document.html(attributes: {'lang': locale.name}),
      Document.head(
        title: fullTitle,
        meta: {'description': ?description, if (!indexable) 'robots': 'noindex'},
        children: [
          if (self != null) link(rel: 'canonical', href: '$base$self'),
          if (indexable)
            for (final MapEntry(key: l, value: path) in alternates.entries)
              link(rel: 'alternate', href: '$base$path', attributes: {'hreflang': l.name}),
          if (indexable && alternates[AppLocale.fallback] != null)
            link(
              rel: 'alternate',
              href: '$base${alternates[AppLocale.fallback]}',
              attributes: {'hreflang': 'x-default'},
            ),
          meta(attributes: {'property': 'og:title', 'content': fullTitle}),
          if (description != null) meta(attributes: {'property': 'og:description', 'content': description!}),
          if (self != null) meta(attributes: {'property': 'og:url', 'content': '$base$self'}),
          meta(attributes: {'property': 'og:locale', 'content': locale == AppLocale.pl ? 'pl_PL' : 'en_GB'}),
          meta(attributes: {'property': 'og:site_name', 'content': strings.siteName}),
        ],
      ),
      header(classes: 'site-header', [
        div(classes: 'container site-header-row', [
          a(classes: 'brand', href: SitePaths.home(locale), [.text(strings.siteName)]),
          nav(classes: 'site-nav', [
            a(href: SitePaths.blog(locale), [.text(strings.navBlog)]),
            a(href: SitePaths.shop(locale), [.text(strings.navShop)]),
            a(href: SitePaths.account(locale), [.text(strings.navAccount)]),
            CartBadge(href: SitePaths.cart(locale), label: strings.navCart),
            if (alternates[locale.other] case final otherPath?)
              a(
                id: 'switch-language',
                href: otherPath,
                attributes: {'hreflang': locale.other.name, 'lang': locale.other.name},
                [
                  .text(strings.switchLanguage),
                ],
              ),
          ]),
        ]),
      ]),
      main_(classes: 'container site-main', [child]),
      footer(classes: 'site-footer', [
        div(classes: 'container', [
          p(classes: 'muted', [.text(strings.footer)]),
        ]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.site-header', [
      css('&').styles(
        border: Border.only(
          bottom: BorderSide(color: Tokens.colorBorder, width: 1.px),
        ),
        backgroundColor: Tokens.colorSurface,
      ),
      css('.site-header-row').styles(
        display: Display.flex,
        padding: Padding.symmetric(vertical: Tokens.space3),
        flexWrap: FlexWrap.wrap,
        justifyContent: JustifyContent.spaceBetween,
        alignItems: AlignItems.center,
        gap: Gap.all(Tokens.space3),
      ),
      css('.brand').styles(color: Tokens.colorText, fontWeight: FontWeight.w700, textDecoration: TextDecoration.none),
      css('.site-nav').styles(
        display: Display.flex,
        flexWrap: FlexWrap.wrap,
        alignItems: AlignItems.center,
        gap: Gap.all(Tokens.space4),
      ),
    ]),
    css('.site-main').styles(
      minHeight: 60.vh,
      padding: Padding.symmetric(vertical: Tokens.space5),
    ),
    css('.site-footer').styles(
      padding: Padding.symmetric(vertical: Tokens.space4),
      border: Border.only(
        top: BorderSide(color: Tokens.colorBorder, width: 1.px),
      ),
    ),
  ];
}
