import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../api/models.dart';
import '../http/responses.dart';
import '../i18n/format.dart';
import '../i18n/paths.dart';
import '../layout/shell.dart';
import '../theme/tokens.g.dart';
import 'page_base.dart';

class CartPage extends GatewayPage {
  const CartPage({required super.locale, this.error, super.key});

  final String? error;

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    context.cacheNothing();
    final cart = await gateway.cart(locale);
    final here = SitePaths.cart(locale);
    return Shell(
      locale: locale,
      title: strings.cartTitle,
      alternates: Shell.samePath(SitePaths.cart),
      indexable: false,
      child: section(classes: 'cart', [
        h1(id: 'page-title', [.text(strings.cartTitle)]),
        if (error == 'empty') p(id: 'cart-error', classes: 'notice error', [.text(strings.cartNeedsItems)]),
        if (cart.items.isEmpty)
          p(id: 'cart-empty', classes: 'muted', [.text(strings.cartEmpty)])
        else ...[
          table(id: 'cart-lines', [
            tbody([
              for (final line in cart.items)
                tr([
                  td([
                    a(href: SitePaths.product(locale, line.slug), [.text(line.name)]),
                  ]),
                  td([.text('× ${line.quantity}')]),
                  td(classes: 'amount', [.text(formatMoney(line.lineTotal, locale))]),
                  td([
                    form(
                      action: '/api/cart/items/${Uri.encodeComponent(line.productId)}/remove',
                      method: FormMethod.post,
                      [
                        input(type: InputType.hidden, name: 'back', value: here),
                        button(classes: 'secondary', type: ButtonType.submit, [.text(strings.remove)]),
                      ],
                    ),
                  ]),
                ]),
            ]),
          ]),
          p(id: 'cart-total', classes: 'total', [.text('${strings.total}: ${formatMoney(cart.total, locale)}')]),
          form(id: 'checkout-form', action: '/api/checkout', method: FormMethod.post, [
            input(type: InputType.hidden, name: 'lang', value: locale.name),
            button(id: 'checkout', type: ButtonType.submit, [.text(strings.checkout)]),
          ]),
        ],
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.cart', [
      css('table').styles(width: 100.percent, raw: {'border-collapse': 'collapse'}),
      css('td').styles(
        padding: Padding.symmetric(vertical: Tokens.space2),
        border: Border.only(
          bottom: BorderSide(color: Tokens.colorBorder, width: 1.px),
        ),
      ),
      css('.amount, .total').styles(textAlign: TextAlign.right),
      css('.total').styles(fontSize: 1.25.rem, fontWeight: FontWeight.w700),
    ]),
  ];
}

/// Where the payment provider sends the customer back. The page shows what
/// the gateway knows: only the provider's webhook marks an order as paid.
class CheckoutReturnPage extends GatewayPage {
  const CheckoutReturnPage({required super.locale, required this.orderId, super.key});

  final String? orderId;

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    context.cacheNothing();
    final id = orderId;
    if (id == null || id.isEmpty) return NotFoundPage(locale: locale);
    final order = await gateway.order(id);
    return Shell(
      locale: locale,
      title: strings.checkoutReturnTitle,
      alternates: Shell.samePath((l) => SitePaths.checkoutReturn(l, id)),
      indexable: false,
      child: section(classes: 'checkout-return', [
        h1(id: 'page-title', [.text(strings.checkoutReturnTitle)]),
        p([.text(strings.orderNumber(order.id))]),
        p(
          id: 'order-status',
          classes: 'notice ${order.status == OrderStatus.paid ? 'success' : 'error'}',
          attributes: {'data-status': order.status.name},
          [.text(strings.orderStatus(order.status))],
        ),
        p([.text('${strings.total}: ${formatMoney(order.total, locale)}')]),
        a(href: SitePaths.shop(locale), [.text(strings.backToShop)]),
      ]),
    );
  }
}
