import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../theme/tokens.g.dart';
import 'cart_api.dart';
import 'cart_events.dart';

/// The cart link in the header, with the number of items.
///
/// The server renders the link without a number, so the HTML of public pages
/// is the same for everybody and can be cached. In the browser the island asks
/// the gateway for the count and follows `qi:cart-count` events.
@client
class CartBadge extends StatefulComponent {
  const CartBadge({required this.href, required this.label, super.key});

  final String href;
  final String label;

  @override
  State<CartBadge> createState() => _CartBadgeState();

  @css
  static List<StyleRule> get styles => [
    css('.cart-link', [
      css('&').styles(display: Display.inlineFlex, alignItems: AlignItems.center, gap: Gap.all(Tokens.space1)),
      css('.cart-count').styles(
        minWidth: 1.5.em,
        padding: Padding.symmetric(horizontal: Tokens.space1),
        radius: BorderRadius.all(Radius.circular(1.em)),
        color: Tokens.colorPrimaryContrast,
        textAlign: TextAlign.center,
        fontSize: 0.8.rem,
        backgroundColor: Tokens.colorAccent,
      ),
    ]),
  ];
}

class _CartBadgeState extends State<CartBadge> {
  int? _count;
  void Function()? _stopListening;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _stopListening = onCartCount((count) => setState(() => _count = count));
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final count = await CartApi.count();
    if (mounted && count != null) setState(() => _count = count);
  }

  @override
  void dispose() {
    _stopListening?.call();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final count = _count;
    return a(id: 'cart-link', classes: 'cart-link', href: component.href, [
      .text(component.label),
      if (count != null && count > 0) span(id: 'cart-count', classes: 'cart-count', [.text('$count')]),
    ]);
  }
}
