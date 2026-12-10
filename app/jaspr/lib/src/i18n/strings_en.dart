import '../api/models.dart';
import 'strings.dart';

class StringsEn extends Strings {
  const StringsEn();

  @override
  String get siteName => 'qi_jaspr';
  @override
  String get languageName => 'English';
  @override
  String get switchLanguage => 'Polski';
  @override
  String get footer => 'An example website built on the qi_jaspr template.';

  @override
  String get navHome => 'Home';
  @override
  String get navBlog => 'Blog';
  @override
  String get navShop => 'Shop';
  @override
  String get navAccount => 'Account';
  @override
  String get navCart => 'Cart';

  @override
  String get blogTitle => 'Blog';
  @override
  String get blogDescription => 'Notes from the workshop: craft, design and technology.';
  @override
  String get readMore => 'Read more';
  @override
  String postByline(String author, String date) => '$author, $date';

  @override
  String get shopTitle => 'Shop';
  @override
  String get shopDescription => 'Ready-made goods, made-to-order products, devices and courses.';
  @override
  String get addToCart => 'Add to cart';
  @override
  String get addingToCart => 'Adding…';
  @override
  String get addedToCart => 'Added to cart';
  @override
  String get quantity => 'Quantity';
  @override
  String productKind(ProductKind kind) => switch (kind) {
    ProductKind.physical => 'Product',
    ProductKind.madeToOrder => 'Made to order',
    ProductKind.device => 'Device',
    ProductKind.course => 'Online course',
  };
  @override
  String leadTime(int days) => 'Ready in $days days';

  @override
  String get cartTitle => 'Cart';
  @override
  String get cartEmpty => 'Your cart is empty.';
  @override
  String get cartNeedsItems => 'Add products before you check out.';
  @override
  String get remove => 'Remove';
  @override
  String get total => 'Total';
  @override
  String get checkout => 'Order and pay';
  @override
  String get checkoutReturnTitle => 'Order status';
  @override
  String orderNumber(String id) => 'Order $id';
  @override
  String orderStatus(OrderStatus status) => switch (status) {
    OrderStatus.pending => 'Waiting for payment',
    OrderStatus.paid => 'Paid',
    OrderStatus.cancelled => 'Not paid (payment cancelled)',
  };
  @override
  String get backToShop => 'Back to the shop';

  @override
  String get loginTitle => 'Sign in';
  @override
  String get email => 'E-mail';
  @override
  String get password => 'Password';
  @override
  String get signIn => 'Sign in';
  @override
  String get signOut => 'Sign out';
  @override
  String get loginInvalid => 'Wrong e-mail or password.';
  @override
  String get loginUnavailable => 'Signing in is unavailable right now. Please try again in a few minutes.';
  @override
  String get demoAccountHint => 'Demo account: demo@example.com / demo1234';
  @override
  String get accountTitle => 'Your account';
  @override
  String hello(String name) => 'Hello, $name!';
  @override
  String get ordersTitle => 'Orders';
  @override
  String get noOrders => 'You have no orders yet.';
  @override
  String get courseAccess => 'You have access to the course.';

  @override
  String get notFoundTitle => 'Page not found';
  @override
  String get notFoundBody => 'The page you are looking for does not exist or has moved.';
  @override
  String get unavailableTitle => 'Service temporarily unavailable';
  @override
  String get unavailableBody => 'We could not load the data. Please try again in a moment.';
}
