import 'locale.dart';

/// Every path of the site, so links are never built by hand.
///
/// Path segments are the same in both languages (`/pl/shop`, `/en/shop`);
/// content slugs come from the API in the language of the page.
abstract final class SitePaths {
  static String home(AppLocale l) => '/${l.name}';
  static String blog(AppLocale l) => '/${l.name}/blog';
  static String blogFeed(AppLocale l) => '/${l.name}/blog/feed.xml';
  static String post(AppLocale l, String slug) => '/${l.name}/blog/${Uri.encodeComponent(slug)}';
  static String shop(AppLocale l) => '/${l.name}/shop';
  static String product(AppLocale l, String slug) => '/${l.name}/shop/${Uri.encodeComponent(slug)}';
  static String cart(AppLocale l) => '/${l.name}/cart';
  static String account(AppLocale l) => '/${l.name}/account';
  static String login(AppLocale l, {String? next, String? error}) {
    final query = {'next': ?next, 'error': ?error};
    final base = '/${l.name}/login';
    return query.isEmpty ? base : '$base?${Uri(queryParameters: query).query}';
  }

  static String checkoutReturn(AppLocale l, String orderId) =>
      '/${l.name}/checkout/return?${Uri(queryParameters: {'order': orderId}).query}';

  /// The same page in the other language, when its path has no content slug.
  static String switchLocale(String path, AppLocale to) {
    final segments = Uri.parse(path).pathSegments.toList();
    if (segments.isNotEmpty && AppLocale.tryParse(segments.first) != null) {
      segments[0] = to.name;
    } else {
      segments.insert(0, to.name);
    }
    return '/${segments.join('/')}';
  }
}
