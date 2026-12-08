import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/localized_digits.dart';

/// "Just now", "5 min ago", "2 h ago", "Yesterday", "Mon", "28 Nov".
String relativeTime(DateTime publishedAt, DateTime now, Locale locale) {
  final diff = now.difference(publishedAt);
  String digits(int n) => localizeDigits(n, locale);

  if (diff.inMinutes < 1) return 'time.just_now'.tr();
  if (diff.inMinutes < 60) {
    return 'time.minutes_ago'.tr(args: [digits(diff.inMinutes)]);
  }
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(publishedAt.year, publishedAt.month, publishedAt.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo == 0) return 'time.hours_ago'.tr(args: [digits(diff.inHours)]);
  if (daysAgo == 1) return 'time.yesterday'.tr();
  final tag = locale.toLanguageTag();
  if (daysAgo < 7) return DateFormat.E(tag).format(publishedAt);
  return DateFormat.MMMd(tag).format(publishedAt);
}
