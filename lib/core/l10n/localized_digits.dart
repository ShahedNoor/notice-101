import 'package:material_ui/material_ui.dart';

const _bengaliDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Shows numbers in Bangla digits when the app is in Bangla.
String localizeDigits(Object value, Locale locale) {
  final text = value.toString();
  if (locale.languageCode != 'bn') return text;
  return text.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => _bengaliDigits[int.parse(m[0]!)],
  );
}
