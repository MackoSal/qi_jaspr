@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'support/fake_gateway.dart';
import 'support/render.dart';

void main() {
  group('routing', () {
    test('/ redirects to the language of the browser', () async {
      expect((await render('/', headers: {'accept-language': 'en-US,en;q=0.9'})).header('location'), '/en');
      final pl = await render('/', headers: {'accept-language': 'de,pl;q=0.5'});
      expect(pl.statusCode, 302);
      expect(pl.header('location'), '/pl');
    });

    test('unknown languages and paths are 404 pages', () async {
      for (final path in ['/de', '/de/shop', '/pl/nope', '/en/shop/no-such-product', '/pl/blog/no-such-post']) {
        final page = await render(path);
        expect(page.statusCode, 404, reason: path);
        expect(page.body, contains('id="not-found"'), reason: path);
        expect(page.body, contains('content="noindex"'), reason: path);
      }
    });
  });

  group('product page', () {
    late Rendered page;
    setUpAll(() async => page = await render('/pl/shop/herbata-zielona'));

    test('is fully rendered on the server', () {
      expect(page.statusCode, 200);
      expect(page.body, contains('<html lang="pl">'));
      expect(page.body, contains('Herbata zielona 100 g'));
      expect(page.body, contains('29,00 zł'));
      expect(page.body, contains('<strong>12 godzin</strong>'));
    });

    test('has canonical, hreflang and Open Graph tags', () {
      expect(page.body, contains('<link href="https://example.test/pl/shop/herbata-zielona" rel="canonical"/>'));
      expect(page.body, contains('hreflang="en" href="https://example.test/en/shop/green-tea"'));
      expect(page.body, contains('hreflang="x-default" href="https://example.test/pl/shop/herbata-zielona"'));
      expect(page.body, contains('<meta property="og:title" content="Herbata zielona 100 g · qi_jaspr"'));
      expect(
        page.body,
        contains('<a id="switch-language" hreflang="en" lang="en" href="/en/shop/green-tea">'),
      );
    });

    test('hydrates the cart islands with their data', () {
      expect(page.body, contains('<!--@add_to_cart_form data={"productId":"p-tea","lang":"pl"'));
      expect(page.body, contains('<!--@cart_badge data={"href":"/pl/cart","label":"Koszyk"}-->'));
      expect(page.body, contains('<script src="main.client.dart.js" defer>'));
      // Works without JavaScript: a real form posting to the gateway.
      expect(page.body, contains('<form class="add-to-cart" action="/api/cart/items" method="post">'));
    });

    test('may be cached publicly', () => expect(page.header('cache-control'), 'public, max-age=60'));
  });

  test('made-to-order product shows its lead time', () async {
    expect((await render('/pl/shop/kubek-na-zamowienie')).body, contains('Czas realizacji: 14 dni'));
  });

  group('personal pages', () {
    test('account redirects to login when nobody is signed in', () async {
      final page = await render('/pl/account');
      expect(page.statusCode, 303);
      expect(page.header('location'), '/pl/login?next=%2Fpl%2Faccount');
      expect(page.header('cache-control'), 'private, no-store');
    });

    test('account shows the user and orders with a session cookie', () async {
      final fake = FakeGateway();
      final page = await render('/en/account', headers: {'cookie': 'session=demo'}, gateway: fake);
      expect(page.statusCode, 200);
      expect(page.body, contains('Hello, Demo!'));
      expect(page.body, contains('id="course-access"'));
      expect(page.header('cache-control'), 'private, no-store');
      expect(fake.requests.every((r) => r.headers['cookie'] == 'session=demo'), isTrue);
    });

    test('cart lists lines and the total', () async {
      final page = await render('/pl/cart', headers: {'cookie': 'session=demo'});
      expect(page.body, contains('Kurs fotografii online'));
      expect(page.body, contains('Razem: 257,00 zł'));
      expect(page.body, contains('action="/api/checkout"'));
      expect(page.header('cache-control'), 'private, no-store');
    });

    test('checkout return shows the order status from the gateway', () async {
      final page = await render('/pl/checkout/return?order=o-fixture', headers: {'cookie': 'session=demo'});
      expect(page.body, contains('data-status="paid"'));
      expect((await render('/pl/checkout/return')).statusCode, 404);
    });

    test('login page shows the error from the gateway redirect', () async {
      final page = await render('/en/login?next=%2Fen%2Fcart&error=invalid');
      expect(page.body, contains('Wrong e-mail or password.'));
      expect(page.body, contains('name="next" value="/en/cart"'));
      final offSite = await render('/en/login?next=https%3A%2F%2Fevil.example');
      expect(offSite.body, isNot(contains('evil.example')));
    });
  });

  test('a failing gateway renders a 503 page, not an error', () async {
    final page = await render('/pl/shop', gateway: FakeGateway(down: true));
    expect(page.statusCode, 503);
    expect(page.body, contains('id="unavailable"'));
    expect(page.header('retry-after'), '30');
  });

  group('feeds', () {
    test('Atom feed of the blog', () async {
      final feed = await render('/en/blog/feed.xml');
      expect(feed.header('content-type'), startsWith('application/atom+xml'));
      final doc = XmlDocument.parse(feed.body);
      final entries = doc.findAllElements('entry').toList();
      expect(entries, hasLength(2));
      expect(entries.first.getElement('title')!.innerText, 'How to brew tea');
      expect(entries.first.getElement('id')!.innerText, 'https://example.test/en/blog/how-to-brew-tea');
    });

    test('sitemap lists both languages with alternates', () async {
      final sitemap = await render('/sitemap.xml');
      final doc = XmlDocument.parse(sitemap.body);
      final locs = doc.findAllElements('loc').map((e) => e.innerText).toList();
      expect(
        locs,
        containsAll(['https://example.test/pl/shop/herbata-zielona', 'https://example.test/en/shop/green-tea']),
      );
      expect(doc.findAllElements('xhtml:link').length, locs.length * 2);
    });
  });
}
