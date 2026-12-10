@TestOn('vm')
library;

import 'package:qi_jaspr/src/api/models.dart';
import 'package:qi_jaspr/src/components/markdown.dart';
import 'package:qi_jaspr/src/config/config.dart';
import 'package:qi_jaspr/src/i18n/format.dart';
import 'package:qi_jaspr/src/i18n/locale.dart';
import 'package:qi_jaspr/src/i18n/paths.dart';
import 'package:test/test.dart';

void main() {
  group('AppLocale.fromAcceptLanguage', () {
    test('picks the best supported language', () {
      expect(AppLocale.fromAcceptLanguage('en-GB,en;q=0.9,pl;q=0.8'), AppLocale.en);
      expect(AppLocale.fromAcceptLanguage('de-DE,de;q=0.9,pl;q=0.5,en;q=0.4'), AppLocale.pl);
      expect(AppLocale.fromAcceptLanguage('pl;q=0.2, en;q=0.9'), AppLocale.en);
    });
    test('falls back to Polish', () {
      expect(AppLocale.fromAcceptLanguage(null), AppLocale.pl);
      expect(AppLocale.fromAcceptLanguage('de,fr'), AppLocale.pl);
      expect(AppLocale.fromAcceptLanguage('en;q=0'), AppLocale.pl);
    });
  });

  group('format', () {
    test('money in both languages', () {
      expect(formatMoney(const Money(2900, 'PLN'), AppLocale.pl), '29,00 zł');
      expect(formatMoney(const Money(2900, 'PLN'), AppLocale.en), 'PLN 29.00');
      expect(formatMoney(const Money(1234505, 'PLN'), AppLocale.pl), '12 345,05 zł');
      expect(formatMoney(const Money(1234505, 'EUR'), AppLocale.en), 'EUR 12,345.05');
    });
    test('dates in both languages', () {
      final date = DateTime.utc(2026, 11, 5, 9);
      expect(formatDate(date, AppLocale.pl), '05.11.2026');
      expect(formatDate(date, AppLocale.en), '5 Nov 2026');
    });
  });

  group('SitePaths', () {
    test('build localized paths and escape slugs', () {
      expect(SitePaths.product(AppLocale.en, 'a b'), '/en/shop/a%20b');
      expect(SitePaths.login(AppLocale.pl), '/pl/login');
      expect(SitePaths.login(AppLocale.pl, next: '/pl/cart'), '/pl/login?next=%2Fpl%2Fcart');
      expect(SitePaths.checkoutReturn(AppLocale.en, 'o-1'), '/en/checkout/return?order=o-1');
    });
    test('switch the language of a path', () {
      expect(SitePaths.switchLocale('/pl/blog', AppLocale.en), '/en/blog');
      expect(SitePaths.switchLocale('/', AppLocale.en), '/en');
    });
  });

  group('markdownToSafeHtml', () {
    test('renders Markdown', () {
      expect(
        markdownToSafeHtml('## Hi\n\n**bold** [x](https://example.com)'),
        allOf(
          contains('<h2>Hi</h2>'),
          contains('<strong>bold</strong>'),
          contains('<a href="https://example.com">x</a>'),
        ),
      );
    });
    test('never passes raw HTML through', () {
      final html = markdownToSafeHtml('<script>alert(1)</script>\n\ntext <img src=x onerror=alert(1)>');
      expect(html, isNot(contains('<script')));
      expect(html, isNot(contains('<img')));
      expect(html, contains('&lt;script&gt;'));
    });
    test('drops unsafe link and image URLs', () {
      final html = markdownToSafeHtml(
        '[a](javascript:alert(1)) [b](//evil.example) ![c](data:text/html,x) [d](/pl/shop)',
      );
      expect(html, isNot(contains('javascript:')));
      expect(html, isNot(contains('//evil.example')));
      expect(html, isNot(contains('data:')));
      expect(html, contains('href="/pl/shop"'));
    });
  });

  group('AppConfig', () {
    test('reads both variables and trims the base URL', () {
      final config = AppConfig.fromEnvironment({
        'GATEWAY_URL': 'http://stub:8000',
        'PUBLIC_BASE_URL': 'https://example.com/',
      });
      expect(config.gatewayUrl, Uri.parse('http://stub:8000'));
      expect(config.publicBaseUrl, 'https://example.com');
    });
    test('falls back to --dart-define-server values, environment wins', () {
      final config = AppConfig.fromEnvironment(
        {'PUBLIC_BASE_URL': 'https://env.example'},
        defines: {'GATEWAY_URL': 'http://define:8000', 'PUBLIC_BASE_URL': 'https://define.example'},
      );
      expect(config.gatewayUrl, Uri.parse('http://define:8000'));
      expect(config.publicBaseUrl, 'https://env.example');
    });
    test('names every missing or invalid variable at once', () {
      expect(
        () => AppConfig.fromEnvironment({'PUBLIC_BASE_URL': 'not a url'}),
        throwsA(isA<ConfigException>().having((e) => e.problems, 'problems', hasLength(2))),
      );
    });
  });
}
