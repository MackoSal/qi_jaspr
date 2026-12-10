import 'package:jaspr/server.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'src/i18n/locale.dart';
import 'src/pages/account_pages.dart';
import 'src/pages/blog_pages.dart';
import 'src/pages/cart_pages.dart';
import 'src/pages/home_page.dart';
import 'src/pages/page_base.dart';
import 'src/pages/shop_pages.dart';
import 'src/pages/sitemap_page.dart';

/// The routes of the site.
///
/// Built only on the server (multi-page routing): every navigation is a page
/// load, and only `@client` components run in the browser.
///
/// - `/` redirects to `/pl` or `/en` from the browser's `Accept-Language`.
/// - Every page lives under `/:lang`; an unknown language is a 404.
/// - Unknown paths render the 404 page with status 404.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return Router(
      redirect: (context, state) {
        if (state.location == '/') {
          return '/${AppLocale.fromAcceptLanguage(context.headers['accept-language']).name}';
        }
        return null;
      },
      errorBuilder: (context, state) => NotFoundPage(locale: _localeOf(state.location)),
      routes: [
        Route(path: '/sitemap.xml', builder: (context, state) => const SitemapPage()),
        Route(
          path: '/:lang',
          builder: (context, state) => _localized(state, (l) => HomePage(locale: l)),
          routes: [
            Route(
              path: 'blog',
              builder: (context, state) => _localized(state, (l) => BlogIndexPage(locale: l)),
              routes: [
                Route(
                  path: 'feed.xml',
                  builder: (context, state) => _localized(state, (l) => BlogFeed(locale: l)),
                ),
                Route(
                  path: ':slug',
                  builder: (context, state) =>
                      _localized(state, (l) => BlogPostPage(locale: l, slug: state.params['slug']!)),
                ),
              ],
            ),
            Route(
              path: 'shop',
              builder: (context, state) => _localized(state, (l) => ShopPage(locale: l)),
              routes: [
                Route(
                  path: ':slug',
                  builder: (context, state) =>
                      _localized(state, (l) => ProductPage(locale: l, slug: state.params['slug']!)),
                ),
              ],
            ),
            Route(
              path: 'login',
              builder: (context, state) => _localized(
                state,
                (l) =>
                    LoginPage(locale: l, next: _sitePath(state.queryParams['next']), error: state.queryParams['error']),
              ),
            ),
            Route(
              path: 'account',
              builder: (context, state) => _localized(state, (l) => AccountPage(locale: l)),
            ),
            Route(
              path: 'cart',
              builder: (context, state) =>
                  _localized(state, (l) => CartPage(locale: l, error: state.queryParams['error'])),
            ),
            Route(
              path: 'checkout/return',
              builder: (context, state) =>
                  _localized(state, (l) => CheckoutReturnPage(locale: l, orderId: state.queryParams['order'])),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the page for the `:lang` of the route, or the 404 page.
  static Component _localized(RouteState state, Component Function(AppLocale) page) {
    final locale = AppLocale.tryParse(state.params['lang']);
    return locale == null ? const NotFoundPage(locale: AppLocale.fallback) : page(locale);
  }

  static AppLocale _localeOf(String location) {
    final first = Uri.parse(location).pathSegments.firstOrNull;
    return AppLocale.tryParse(first) ?? AppLocale.fallback;
  }

  /// Keeps `next` only if it is a path on this site (no open redirect).
  static String? _sitePath(String? path) =>
      path != null && path.startsWith('/') && !path.startsWith('//') && !path.contains('\\') ? path : null;
}
