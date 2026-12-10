import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/gateway_client.dart';
import '../components/client/add_to_cart_form.dart';
import '../components/markdown.dart';
import '../http/responses.dart';
import '../i18n/format.dart';
import '../i18n/locale.dart';
import '../i18n/paths.dart';
import '../layout/shell.dart';
import '../theme/tokens.g.dart';
import 'page_base.dart';

class ShopPage extends GatewayPage {
  const ShopPage({required super.locale, super.key});

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final products = await gateway.products(locale);
    context.cachePublicly();
    return Shell(
      locale: locale,
      title: strings.shopTitle,
      description: strings.shopDescription,
      alternates: Shell.samePath(SitePaths.shop),
      child: Component.fragment([
        h1(id: 'page-title', [.text(strings.shopTitle)]),
        p(classes: 'muted', [.text(strings.shopDescription)]),
        div(classes: 'product-grid', [
          for (final item in products)
            article(classes: 'product-card notice', [
              img(src: item.imageUrl, alt: '', width: 320, height: 200),
              span(classes: 'kind', [.text(strings.productKind(item.kind))]),
              h2([
                a(href: SitePaths.product(locale, item.slug), [.text(item.name)]),
              ]),
              p([.text(item.summary)]),
              p(classes: 'price', [.text(formatMoney(item.price, locale))]),
            ]),
        ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.product-grid').styles(
      display: Display.grid,
      gap: Gap.all(Tokens.space4),
      raw: {'grid-template-columns': 'repeat(auto-fill, minmax(15rem, 1fr))'},
    ),
    css('.kind').styles(color: Tokens.colorAccent, fontSize: 0.85.rem, fontWeight: FontWeight.w600),
    css('.price').styles(fontSize: 1.25.rem, fontWeight: FontWeight.w700),
  ];
}

class ProductPage extends GatewayPage {
  const ProductPage({required super.locale, required this.slug, super.key});

  final String slug;

  @override
  Future<Component> load(BuildContext context, GatewayClient gateway) async {
    final product = await gateway.product(slug, locale);
    final info = product.summary;
    context.cachePublicly();
    final leadTime = product.leadTimeDays;
    return Shell(
      locale: locale,
      title: info.name,
      description: info.summary,
      alternates: {
        AppLocale.pl: SitePaths.product(AppLocale.pl, product.alternates.pl),
        AppLocale.en: SitePaths.product(AppLocale.en, product.alternates.en),
      },
      child: article(classes: 'product', [
        img(src: info.imageUrl, alt: '', width: 640, height: 400),
        div([
          span(classes: 'kind', [.text(strings.productKind(info.kind))]),
          h1(id: 'page-title', [.text(info.name)]),
          p(id: 'price', classes: 'price', [.text(formatMoney(info.price, locale))]),
          if (leadTime != null) p(id: 'lead-time', [.text(strings.leadTime(leadTime))]),
          Markdown(product.descriptionMd),
          AddToCartForm(
            productId: info.id,
            lang: locale.name,
            back: SitePaths.cart(locale),
            label: strings.addToCart,
            busyLabel: strings.addingToCart,
            doneLabel: strings.addedToCart,
          ),
        ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.product').styles(
      display: Display.grid,
      gap: Gap.all(Tokens.space5),
      raw: {'grid-template-columns': 'repeat(auto-fit, minmax(18rem, 1fr))'},
    ),
  ];
}
