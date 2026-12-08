import 'dart:async';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_failure.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

Notice buildNotice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
  publishedAt: DateTime(2026, 12, 8, 9),
  isRead: isRead,
);

/// In-memory repository for controller tests.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository(this.notices);

  List<Notice> notices;
  bool failSaves = false;
  bool failLoads = false;
  int markAsReadCalls = 0;
  Completer<void>? saveGate;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    if (failLoads) throw const NoticesFailure(NoticesFailureReason.offline);
    return NoticeFeed(serverTime: DateTime(2026, 12, 8, 12), notices: notices);
  }

  Future<void> _save() async {
    if (saveGate != null) await saveGate!.future;
    if (failSaves) throw const NoticesFailure(NoticesFailureReason.server);
  }

  @override
  Future<void> markAsRead(String id) async {
    markAsReadCalls++;
    await _save();
  }

  @override
  Future<void> markAsUnread(String id) => _save();

  @override
  Future<int> markAllAsRead() async {
    await _save();
    return notices.where((n) => !n.isRead).length;
  }
}
