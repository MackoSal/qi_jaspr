/// Data types of the gateway API (contract/openapi.yaml), written by hand.
///
/// Each `fromJson` reads exactly the fields the contract requires and throws a
/// [FormatException] when the gateway sends something else.
library;

typedef Json = Map<String, Object?>;

T _field<T>(Json json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('Expected "$key" to be $T, got ${value.runtimeType}', json);
}

List<T> _list<T>(Json json, String key, T Function(Json) parse) =>
    _field<List<Object?>>(json, key).map((e) => parse(e as Json)).toList();

class Money {
  const Money(this.amountMinor, this.currency);
  factory Money.fromJson(Json json) => Money(_field<int>(json, 'amount_minor'), _field<String>(json, 'currency'));

  final int amountMinor;
  final String currency;
}

/// Slug of the same item in each language.
class Alternates {
  const Alternates({required this.pl, required this.en});
  factory Alternates.fromJson(Json json) => Alternates(pl: _field<String>(json, 'pl'), en: _field<String>(json, 'en'));

  final String pl;
  final String en;
}

class HomeSection {
  const HomeSection({required this.title, required this.bodyMd});
  factory HomeSection.fromJson(Json json) =>
      HomeSection(title: _field<String>(json, 'title'), bodyMd: _field<String>(json, 'body_md'));

  final String title;
  final String bodyMd;
}

class HomePage {
  const HomePage({required this.title, required this.lead, required this.sections});
  factory HomePage.fromJson(Json json) => HomePage(
    title: _field<String>(json, 'title'),
    lead: _field<String>(json, 'lead'),
    sections: _list(json, 'sections', HomeSection.fromJson),
  );

  final String title;
  final String lead;
  final List<HomeSection> sections;
}

enum ProductKind {
  physical('physical'),
  madeToOrder('made_to_order'),
  device('device'),
  course('course');

  const ProductKind(this.wire);
  final String wire;

  static ProductKind parse(String wire) =>
      values.firstWhere((k) => k.wire == wire, orElse: () => throw FormatException('Unknown product kind', wire));
}

class ProductSummary {
  const ProductSummary({
    required this.id,
    required this.slug,
    required this.kind,
    required this.name,
    required this.summary,
    required this.price,
    required this.imageUrl,
  });

  factory ProductSummary.fromJson(Json json) => ProductSummary(
    id: _field<String>(json, 'id'),
    slug: _field<String>(json, 'slug'),
    kind: ProductKind.parse(_field<String>(json, 'kind')),
    name: _field<String>(json, 'name'),
    summary: _field<String>(json, 'summary'),
    price: Money.fromJson(_field<Json>(json, 'price')),
    imageUrl: _field<String>(json, 'image_url'),
  );

  final String id;
  final String slug;
  final ProductKind kind;
  final String name;
  final String summary;
  final Money price;
  final String imageUrl;
}

class Product {
  const Product({
    required this.summary,
    required this.descriptionMd,
    required this.leadTimeDays,
    required this.alternates,
  });
  factory Product.fromJson(Json json) => Product(
    summary: ProductSummary.fromJson(json),
    descriptionMd: _field<String>(json, 'description_md'),
    leadTimeDays: _field<int?>(json, 'lead_time_days'),
    alternates: Alternates.fromJson(_field<Json>(json, 'alternates')),
  );

  final ProductSummary summary;
  final String descriptionMd;
  final int? leadTimeDays;
  final Alternates alternates;
}

class PostSummary {
  const PostSummary({
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.publishedAt,
    required this.author,
  });

  factory PostSummary.fromJson(Json json) => PostSummary(
    slug: _field<String>(json, 'slug'),
    title: _field<String>(json, 'title'),
    excerpt: _field<String>(json, 'excerpt'),
    publishedAt: DateTime.parse(_field<String>(json, 'published_at')),
    author: _field<String>(_field<Json>(json, 'author'), 'name'),
  );

  final String slug;
  final String title;
  final String excerpt;
  final DateTime publishedAt;
  final String author;
}

class Post {
  const Post({required this.summary, required this.bodyMd, required this.alternates});
  factory Post.fromJson(Json json) => Post(
    summary: PostSummary.fromJson(json),
    bodyMd: _field<String>(json, 'body_md'),
    alternates: Alternates.fromJson(_field<Json>(json, 'alternates')),
  );

  final PostSummary summary;
  final String bodyMd;
  final Alternates alternates;
}

class User {
  const User({required this.id, required this.email, required this.name});
  factory User.fromJson(Json json) =>
      User(id: _field<String>(json, 'id'), email: _field<String>(json, 'email'), name: _field<String>(json, 'name'));

  final String id;
  final String email;
  final String name;
}

class CartLine {
  const CartLine({
    required this.productId,
    required this.kind,
    required this.slug,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory CartLine.fromJson(Json json) => CartLine(
    productId: _field<String>(json, 'product_id'),
    kind: ProductKind.parse(_field<String>(json, 'kind')),
    slug: _field<String>(json, 'slug'),
    name: _field<String>(json, 'name'),
    quantity: _field<int>(json, 'quantity'),
    unitPrice: Money.fromJson(_field<Json>(json, 'unit_price')),
    lineTotal: Money.fromJson(_field<Json>(json, 'line_total')),
  );

  final String productId;
  final ProductKind kind;
  final String slug;
  final String name;
  final int quantity;
  final Money unitPrice;
  final Money lineTotal;
}

class Cart {
  const Cart({required this.items, required this.count, required this.total});
  factory Cart.fromJson(Json json) => Cart(
    items: _list(json, 'items', CartLine.fromJson),
    count: _field<int>(json, 'count'),
    total: Money.fromJson(_field<Json>(json, 'total')),
  );

  final List<CartLine> items;
  final int count;
  final Money total;
}

enum OrderStatus {
  pending,
  paid,
  cancelled;

  static OrderStatus parse(String wire) =>
      values.firstWhere((s) => s.name == wire, orElse: () => throw FormatException('Unknown order status', wire));
}

class Order {
  const Order({
    required this.id,
    required this.status,
    required this.items,
    required this.total,
    required this.createdAt,
  });
  factory Order.fromJson(Json json) => Order(
    id: _field<String>(json, 'id'),
    status: OrderStatus.parse(_field<String>(json, 'status')),
    items: _list(json, 'items', CartLine.fromJson),
    total: Money.fromJson(_field<Json>(json, 'total')),
    createdAt: DateTime.parse(_field<String>(json, 'created_at')),
  );

  final String id;
  final OrderStatus status;
  final List<CartLine> items;
  final Money total;
  final DateTime createdAt;
}
