/// The languages of the site. The first one is the default.
enum AppLocale {
  pl,
  en;

  static const AppLocale fallback = AppLocale.pl;

  /// The locale named by a URL segment, or null for an unknown one.
  static AppLocale? tryParse(String? code) {
    for (final locale in values) {
      if (locale.name == code) return locale;
    }
    return null;
  }

  /// The best locale for an `Accept-Language` header, e.g. `en-GB,en;q=0.9`.
  static AppLocale fromAcceptLanguage(String? header) {
    if (header == null || header.isEmpty) return fallback;
    final ranked = <(String, double)>[];
    for (final part in header.split(',')) {
      final pieces = part.trim().split(';');
      final tag = pieces.first.trim().toLowerCase();
      var quality = 1.0;
      for (final p in pieces.skip(1)) {
        final kv = p.trim().split('=');
        if (kv.length == 2 && kv[0] == 'q') quality = double.tryParse(kv[1]) ?? 0;
      }
      if (tag.isNotEmpty) ranked.add((tag, quality));
    }
    ranked.sort((a, b) => b.$2.compareTo(a.$2));
    for (final (tag, quality) in ranked) {
      if (quality <= 0) continue;
      final match = tryParse(tag.split('-').first);
      if (match != null) return match;
    }
    return fallback;
  }

  /// The other language, for the language switcher.
  AppLocale get other => this == AppLocale.pl ? AppLocale.en : AppLocale.pl;
}
