@TestOn('vm')
library;

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qi_jaspr/src/api/gateway_client.dart';
import 'package:qi_jaspr/src/api/models.dart';
import 'package:qi_jaspr/src/i18n/locale.dart';
import 'package:test/test.dart';

import 'support/fake_gateway.dart';

GatewayClient clientFor(FakeGateway fake, {Map<String, String> headers = const {}}) =>
    GatewayClient(baseUrl: Uri.parse('http://gateway.test'), httpClient: fake.client, forwardHeaders: headers);

void main() {
  test('parses every fixture exported from the stub', () async {
    final gateway = clientFor(FakeGateway(), headers: {'cookie': 'session=demo'});
    expect((await gateway.homePage(AppLocale.en)).sections, isNotEmpty);
    final products = await gateway.products(AppLocale.pl);
    expect(products.map((p) => p.kind), containsAll(ProductKind.values));
    final product = await gateway.product('kubek-na-zamowienie', AppLocale.pl);
    expect(product.leadTimeDays, 14);
    expect(product.alternates.en, 'made-to-order-mug');
    expect((await gateway.posts(AppLocale.en)).first.publishedAt.isUtc, isTrue);
    expect((await gateway.post('what-is-a-glaze', AppLocale.en)).alternates.pl, 'czym-jest-glazura');
    expect((await gateway.me()).email, 'demo@example.com');
    final cart = await gateway.cart(AppLocale.pl);
    expect(cart.count, 3);
    expect(cart.total.amountMinor, 25700);
    final order = await gateway.order('o-fixture');
    expect(order.status, OrderStatus.paid);
    expect(order.items.map((l) => l.kind), contains(ProductKind.course));
    expect(await gateway.orders(), hasLength(1));
  });

  test('forwards only the cookie and language of the browser request', () async {
    final fake = FakeGateway();
    await clientFor(fake, headers: {'cookie': 'session=demo', 'accept-language': 'en'}).me();
    final sent = fake.requests.single;
    expect(sent.headers['cookie'], 'session=demo');
    expect(sent.headers['accept-language'], 'en');
    expect(sent.url.toString(), 'http://gateway.test/api/me');
  });

  test('turns gateway errors into ApiException with the status code', () async {
    final gateway = clientFor(FakeGateway());
    await expectLater(gateway.me(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)));
    await expectLater(
      gateway.product('nope', AppLocale.pl),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'no such product')),
    );
    await expectLater(
      clientFor(FakeGateway(down: true)).posts(AppLocale.pl),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 500)),
    );
  });

  test('an unreachable gateway is a 503', () async {
    final unreachable = MockClient((_) => throw http.ClientException('connection refused'));
    final gateway = GatewayClient(baseUrl: Uri.parse('http://gateway.test'), httpClient: unreachable);
    await expectLater(gateway.me(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 503)));
  });
}
