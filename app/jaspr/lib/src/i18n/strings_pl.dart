import '../api/models.dart';
import 'strings.dart';

class StringsPl extends Strings {
  const StringsPl();

  @override
  String get siteName => 'qi_jaspr';
  @override
  String get languageName => 'Polski';
  @override
  String get switchLanguage => 'English';
  @override
  String get footer => 'Przykładowa strona zbudowana na szablonie qi_jaspr.';

  @override
  String get navHome => 'Start';
  @override
  String get navBlog => 'Blog';
  @override
  String get navShop => 'Sklep';
  @override
  String get navAccount => 'Konto';
  @override
  String get navCart => 'Koszyk';

  @override
  String get blogTitle => 'Blog';
  @override
  String get blogDescription => 'Wiedza z pracowni: rzemiosło, design i technologia.';
  @override
  String get readMore => 'Czytaj dalej';
  @override
  String postByline(String author, String date) => '$author, $date';

  @override
  String get shopTitle => 'Sklep';
  @override
  String get shopDescription => 'Produkty gotowe, na zamówienie, urządzenia i kursy.';
  @override
  String get addToCart => 'Dodaj do koszyka';
  @override
  String get addingToCart => 'Dodawanie…';
  @override
  String get addedToCart => 'Dodano do koszyka';
  @override
  String get quantity => 'Ilość';
  @override
  String productKind(ProductKind kind) => switch (kind) {
    ProductKind.physical => 'Produkt',
    ProductKind.madeToOrder => 'Na zamówienie',
    ProductKind.device => 'Urządzenie',
    ProductKind.course => 'Kurs online',
  };
  @override
  String leadTime(int days) => 'Czas realizacji: $days dni';

  @override
  String get cartTitle => 'Koszyk';
  @override
  String get cartEmpty => 'Koszyk jest pusty.';
  @override
  String get cartNeedsItems => 'Dodaj produkty, zanim przejdziesz do płatności.';
  @override
  String get remove => 'Usuń';
  @override
  String get total => 'Razem';
  @override
  String get checkout => 'Zamawiam i płacę';
  @override
  String get checkoutReturnTitle => 'Status zamówienia';
  @override
  String orderNumber(String id) => 'Zamówienie $id';
  @override
  String orderStatus(OrderStatus status) => switch (status) {
    OrderStatus.pending => 'Czeka na płatność',
    OrderStatus.paid => 'Opłacone',
    OrderStatus.cancelled => 'Nieopłacone (płatność anulowana)',
  };
  @override
  String get backToShop => 'Wróć do sklepu';

  @override
  String get loginTitle => 'Logowanie';
  @override
  String get email => 'E-mail';
  @override
  String get password => 'Hasło';
  @override
  String get signIn => 'Zaloguj się';
  @override
  String get signOut => 'Wyloguj się';
  @override
  String get loginInvalid => 'Nieprawidłowy e-mail lub hasło.';
  @override
  String get loginUnavailable => 'Logowanie jest chwilowo niedostępne. Spróbuj za kilka minut.';
  @override
  String get demoAccountHint => 'Konto demo: demo@example.com / demo1234';
  @override
  String get accountTitle => 'Twoje konto';
  @override
  String hello(String name) => 'Witaj, $name!';
  @override
  String get ordersTitle => 'Zamówienia';
  @override
  String get noOrders => 'Nie masz jeszcze zamówień.';
  @override
  String get courseAccess => 'Masz dostęp do kursu.';

  @override
  String get notFoundTitle => 'Nie znaleziono strony';
  @override
  String get notFoundBody => 'Strona, której szukasz, nie istnieje lub została przeniesiona.';
  @override
  String get unavailableTitle => 'Serwis chwilowo niedostępny';
  @override
  String get unavailableBody => 'Nie udało się pobrać danych. Spróbuj ponownie za chwilę.';
}
