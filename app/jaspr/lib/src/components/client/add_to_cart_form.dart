import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../../theme/tokens.g.dart';
import 'cart_api.dart';
import 'cart_events.dart';

/// "Add to cart" on a product page.
///
/// Without JavaScript this is a plain HTML form: the gateway adds the product
/// and redirects to [back]. In the browser the island takes over the submit,
/// adds the product with a JSON request, stays on the page, and updates the
/// cart badge. If that request fails, the form is submitted normally.
@client
class AddToCartForm extends StatefulComponent {
  const AddToCartForm({
    required this.productId,
    required this.lang,
    required this.back,
    required this.label,
    required this.busyLabel,
    required this.doneLabel,
    super.key,
  });

  final String productId;
  final String lang;
  final String back;
  final String label;
  final String busyLabel;
  final String doneLabel;

  @override
  State<AddToCartForm> createState() => _AddToCartFormState();

  @css
  static List<StyleRule> get styles => [
    css('.add-to-cart', [
      css('&').styles(display: Display.flex, alignItems: AlignItems.center, gap: Gap.all(Tokens.space3)),
      css('.added').styles(color: Tokens.colorSuccess),
    ]),
  ];
}

class _AddToCartFormState extends State<AddToCartForm> {
  bool _busy = false;
  bool _done = false;

  Future<void> _submit(web.Event event) async {
    event.preventDefault();
    final form = event.target as web.HTMLFormElement;
    setState(() => _busy = true);
    final count = await CartApi.add(component.productId, component.lang);
    if (!mounted) return;
    if (count == null) {
      form.submit(); // fall back to the plain form
      return;
    }
    publishCartCount(count);
    setState(() {
      _busy = false;
      _done = true;
    });
  }

  @override
  Component build(BuildContext context) {
    return form(
      classes: 'add-to-cart',
      action: '/api/cart/items',
      method: FormMethod.post,
      events: {'submit': (event) => unawaited(_submit(event))},
      [
        input(type: InputType.hidden, name: 'product_id', value: component.productId),
        input(type: InputType.hidden, name: 'quantity', value: '1'),
        input(type: InputType.hidden, name: 'back', value: component.back),
        button(id: 'add-to-cart', type: ButtonType.submit, disabled: _busy, [
          .text(_busy ? component.busyLabel : component.label),
        ]),
        if (_done) span(id: 'added-to-cart', classes: 'added', [.text(component.doneLabel)]),
      ],
    );
  }
}
