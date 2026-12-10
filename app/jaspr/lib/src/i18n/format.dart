import '../api/models.dart';
import 'locale.dart';

const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// `29,00 zł` in Polish, `PLN 29.00` in English.
String formatMoney(Money money, AppLocale locale) {
  final whole = money.amountMinor ~/ 100;
  final cents = (money.amountMinor % 100).toString().padLeft(2, '0');
  final grouped = _group(whole, locale == AppLocale.pl ? ' ' : ',');
  return switch (locale) {
    AppLocale.pl => '$grouped,$cents ${money.currency == 'PLN' ? 'zł' : money.currency}',
    AppLocale.en => '${money.currency} $grouped.$cents',
  };
}

/// `20.11.2026` in Polish, `20 Nov 2026` in English (UTC date).
String formatDate(DateTime date, AppLocale locale) {
  final d = date.toUtc();
  return switch (locale) {
    AppLocale.pl => '${_two(d.day)}.${_two(d.month)}.${d.year}',
    AppLocale.en => '${d.day} ${_monthsEn[d.month - 1]} ${d.year}',
  };
}

String _two(int n) => n.toString().padLeft(2, '0');

String _group(int value, String separator) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(separator);
    out.write(digits[i]);
  }
  return out.toString();
}
