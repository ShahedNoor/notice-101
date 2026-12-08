import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_filter.dart';
import '../domain/notices_failure.dart';
import '../domain/notices_repository.dart';

part 'notices_controller.g.dart';

/// Owns the notice list. Read changes are optimistic: the UI updates first,
/// then the save runs, and a failed save rolls the change back.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Ids with a save in flight. Protects against double taps.
  final _pending = <String>{};
  bool _markingAll = false;

  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticeFeed> build() => _repository.fetchNotices();

  /// Used by the Retry button on the error screen. Shows the skeleton again.
  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.fetchNotices);
  }

  /// Pull to refresh. Keeps the current list on screen if the refresh fails.
  /// Returns false on failure so the screen can tell the user.
  Future<bool> refresh() async {
    try {
      state = AsyncData(await _repository.fetchNotices());
      return true;
    } on NoticesFailure catch (e, st) {
      if (!state.hasValue) state = AsyncError(e, st);
      return false;
    }
  }

  /// Marks one notice read straight away. Returns false if the save failed
  /// and the notice was rolled back to unread.
  Future<bool> markAsRead(String id) => _setRead(id, isRead: true);

  Future<bool> markAsUnread(String id) => _setRead(id, isRead: false);

  Future<bool> _setRead(String id, {required bool isRead}) async {
    final notice = _find(id);
    if (notice == null || notice.isRead == isRead) return true;
    if (!_pending.add(id)) return true; // already saving this one

    _apply({id}, isRead: isRead);
    try {
      isRead
          ? await _repository.markAsRead(id)
          : await _repository.markAsUnread(id);
      return true;
    } on NoticesFailure {
      _apply({id}, isRead: !isRead);
      return false;
    } finally {
      _pending.remove(id);
    }
  }

  /// Returns false if the save failed and every notice went back to unread.
  Future<bool> markAllAsRead() async {
    final feed = state.value;
    if (feed == null || _markingAll) return true;
    final ids = {
      for (final n in feed.notices)
        if (!n.isRead && !_pending.contains(n.id)) n.id,
    };
    if (ids.isEmpty) return true;

    _markingAll = true;
    _pending.addAll(ids);
    _apply(ids, isRead: true);
    try {
      await _repository.markAllAsRead();
      return true;
    } on NoticesFailure {
      _apply(ids, isRead: false);
      return false;
    } finally {
      _pending.removeAll(ids);
      _markingAll = false;
    }
  }

  Notice? _find(String id) {
    for (final n in state.value?.notices ?? const <Notice>[]) {
      if (n.id == id) return n;
    }
    return null;
  }

  void _apply(Set<String> ids, {required bool isRead}) {
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData(feed.withReadState(ids, isRead: isRead));
  }
}

@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// Ids of cards that are open (expanded in place).
@Riverpod(keepAlive: true)
class ExpandedNotices extends _$ExpandedNotices {
  @override
  Set<String> build() => const {};

  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  void collapse(String id) => state = {...state}..remove(id);
}

@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;
