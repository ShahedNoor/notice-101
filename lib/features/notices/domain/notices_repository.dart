import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notices_repository.g.dart';

/// Contract the presentation layer depends on. The data layer implements it.
/// Every method throws [NoticesFailure] on error.
abstract interface class NoticesRepository {
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  /// Returns how many notices were updated.
  Future<int> markAllAsRead();
}

/// Bound to the real implementation in `main.dart`, so screens never import
/// the data layer.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider is overridden in main');
}
