import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_server.dart';
import 'package:notice_101/features/notices/data/notices_api.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_state_store.dart';
import 'package:notice_101/features/notices/domain/notices_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final seed = File('assets/mock/notices.json').readAsStringSync();
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  NoticesRepositoryImpl buildRepository({
    MockFailureSwitches? switches,
    MockNoticesServer? server,
  }) {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..httpClientAdapter = MockNoticesAdapter(
        server: server ?? MockNoticesServer(loadSeed: () async => seed),
        switches: switches,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
        checkConnectivity: false,
      );
    return NoticesRepositoryImpl(
      api: NoticesApi(dio),
      store: ReadStateStore(prefs),
    );
  }

  test('loads 12 notices, newest first, in both languages', () async {
    final feed = await buildRepository().fetchNotices();
    expect(feed.notices, hasLength(12));
    expect(feed.notices.every((n) => n.title.bn.isNotEmpty), isTrue);
    for (var i = 1; i < feed.notices.length; i++) {
      expect(
        feed.notices[i - 1].publishedAt.isAfter(feed.notices[i].publishedAt) ||
            feed.notices[i - 1].publishedAt == feed.notices[i].publishedAt,
        isTrue,
      );
    }
  });

  test('unread filter returns only unread notices', () async {
    final feed = await buildRepository().fetchNotices(unreadOnly: true);
    expect(feed.notices, isNotEmpty);
    expect(feed.notices.every((n) => !n.isRead), isTrue);
  });

  test('the next GET returns the new read state', () async {
    final repository = buildRepository();
    await repository.fetchNotices();
    await repository.markAsRead('n_001');
    final feed = await repository.fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('read state survives a restart (new mock server)', () async {
    await buildRepository().markAsRead('n_001');
    // A fresh server forgets everything, like after an app restart.
    final feed = await buildRepository().fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('read all marks everything read and is saved', () async {
    final repository = buildRepository();
    await repository.fetchNotices();
    expect(await repository.markAllAsRead(), greaterThan(0));
    final afterRestart = await buildRepository().fetchNotices();
    expect(afterRestart.unreadCount, 0);
  });

  test('a debug failure becomes a NoticesFailure, only once', () async {
    var fail = true;
    final repository = buildRepository(
      switches: MockFailureSwitches(
        failNextLoad: () {
          final value = fail;
          fail = false;
          return value;
        },
        failNextSave: () => false,
        emptyNextLoad: () => false,
      ),
    );
    await expectLater(
      repository.fetchNotices(),
      throwsA(isA<NoticesFailure>()),
    );
    expect((await repository.fetchNotices()).notices, hasLength(12));
  });

  test('no notice is dated in the future', () async {
    final now = DateTime.now();
    final feed = await buildRepository().fetchNotices();
    expect(feed.notices.every((n) => !n.publishedAt.isAfter(now)), isTrue);
  });
}
