@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'package:qi_jaspr/src/components/client/add_to_cart_form.dart';
import 'package:qi_jaspr/src/components/client/cart_badge.dart';

void main() {
  testClient('cart badge renders its link before the count is known', (tester) async {
    tester.pumpComponent(const CartBadge(href: '/pl/cart', label: 'Koszyk'));
    expect(find.text('Koszyk'), findsOneComponent);
  });

  testClient('add-to-cart form keeps a working plain HTML form', (tester) async {
    tester.pumpComponent(
      const AddToCartForm(
        productId: 'p-tea',
        lang: 'pl',
        back: '/pl/cart',
        label: 'Dodaj do koszyka',
        busyLabel: 'Dodawanie…',
        doneLabel: 'Dodano',
      ),
    );
    expect(find.tag('form'), findsOneComponent);
    expect(find.tag('input'), findsNComponents(3));
    expect(find.text('Dodaj do koszyka'), findsOneComponent);
  });
}
