import 'notice.dart';

/// The chips above the list. Unread is a state filter; the rest are categories.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => !notice.isRead,
    NoticeFilter.exams => notice.category == NoticeCategory.exams,
    NoticeFilter.classes => notice.category == NoticeCategory.classes,
    NoticeFilter.general => notice.category == NoticeCategory.general,
  };

  bool get isCategory =>
      this != NoticeFilter.all && this != NoticeFilter.unread;
}
