import '../api/models.dart';
import 'locale.dart';
import 'strings_en.dart';
import 'strings_pl.dart';

/// Every text of the site's interface. Content (products, posts, pages) comes
/// translated from the API; only the interface is translated here.
///
/// Each language implements this class, so a missing translation is a compile
/// error, not an empty label.
abstract class Strings {
  const Strings();

  static Strings of(AppLocale locale) => switch (locale) {
    AppLocale.pl => const StringsPl(),
    AppLocale.en => const StringsEn(),
  };

  String get siteName;
  String get languageName;
  String get switchLanguage;
  String get footer;

  // Navigation
  String get navHome;
  String get navBlog;
  String get navShop;
  String get navAccount;
  String get navCart;

  // Blog
  String get blogTitle;
  String get blogDescription;
  String get readMore;
  String postByline(String author, String date);

  // Shop
  String get shopTitle;
  String get shopDescription;
  String get addToCart;
  String get addingToCart;
  String get addedToCart;
  String get quantity;
  String productKind(ProductKind kind);
  String leadTime(int days);

  // Cart and checkout
  String get cartTitle;
  String get cartEmpty;
  String get cartNeedsItems;
  String get remove;
  String get total;
  String get checkout;
  String get checkoutReturnTitle;
  String orderNumber(String id);
  String orderStatus(OrderStatus status);
  String get backToShop;

  // Account
  String get loginTitle;
  String get email;
  String get password;
  String get signIn;
  String get signOut;
  String get loginInvalid;
  String get loginUnavailable;
  String get demoAccountHint;
  String get accountTitle;
  String hello(String name);
  String get ordersTitle;
  String get noOrders;
  String get courseAccess;

  // Errors
  String get notFoundTitle;
  String get notFoundBody;
  String get unavailableTitle;
  String get unavailableBody;
}
