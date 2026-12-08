import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { exams, classes, general }

/// Text that exists in both English and Bangla.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  String forLanguage(String languageCode) => languageCode == 'bn' ? bn : en;
}

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  bool get hasAttachment => link != null && link!.isNotEmpty;
}

/// The list plus the server's clock, used for "2 h ago" labels.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const NoticeFeed._();

  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  NoticeFeed withReadState(Set<String> ids, {required bool isRead}) {
    return copyWith(
      notices: [
        for (final n in notices)
          ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
      ],
    );
  }
}
