import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notices_failure.dart';
import '../domain/notices_repository.dart';
import 'notices_api.dart';
import 'read_state_store.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({required this._api, required this._store});

  final NoticesApi _api;
  final ReadStateStore _store;

  /// Ids from the last fetch, used to save "read all" on the device.
  Set<String> _knownIds = {};

  @override
  Future<NoticeFeed> fetchNotices({
    bool unreadOnly = false,
  }) => _guard(() async {
    final response = await _api.getNotices(unreadOnly: unreadOnly);
    final saved = _store.load();
    if (!unreadOnly) _knownIds = {for (final dto in response.notices) dto.id};
    final notices = [
      for (final dto in response.notices)
        dto.toDomain().copyWith(isRead: saved[dto.id] ?? dto.isRead),
    ];
    return NoticeFeed(
      serverTime: response.serverTime,
      notices: unreadOnly ? notices.where((n) => !n.isRead).toList() : notices,
    );
  });

  @override
  Future<void> markAsRead(String id) => _guard(() async {
    await _api.markAsRead(id);
    await _store.save({id: true});
  });

  @override
  Future<void> markAsUnread(String id) => _guard(() async {
    await _api.markAsUnread(id);
    await _store.save({id: false});
  });

  @override
  Future<int> markAllAsRead() => _guard(() async {
    final updated = await _api.markAllAsRead();
    await _store.save({for (final id in _knownIds) id: true});
    return updated;
  });

  /// Turns Dio errors into a [NoticesFailure], so the UI never sees raw errors.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw NoticesFailure(switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => NoticesFailureReason.offline,
        DioExceptionType.badResponse => NoticesFailureReason.server,
        _ => NoticesFailureReason.unknown,
      });
    } on FormatException {
      throw const NoticesFailure(NoticesFailureReason.unknown);
    }
  }
}
