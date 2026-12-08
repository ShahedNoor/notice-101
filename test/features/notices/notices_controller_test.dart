import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

import 'fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeNoticesRepository([
      buildNotice('a'),
      buildNotice('b'),
      buildNotice('c', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  int unread() => container.read(unreadCountProvider);
  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .value!
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;

  Future<void> load() async {
    container.listen(unreadCountProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  }

  test('marks a notice read at once, before the save finishes', () async {
    await load();
    repository.saveGate = Completer();

    final future = controller().markAsRead('a');
    expect(isRead('a'), isTrue);
    expect(unread(), 1);

    repository.saveGate!.complete();
    expect(await future, isTrue);
    expect(isRead('a'), isTrue);
  });

  test('rolls back to unread when the save fails', () async {
    await load();
    repository.failSaves = true;

    expect(await controller().markAsRead('a'), isFalse);
    expect(isRead('a'), isFalse);
    expect(unread(), 2);
  });

  test('ignores a double tap while a save is in flight', () async {
    await load();
    repository.saveGate = Completer();

    final first = controller().markAsRead('a');
    final second = controller().markAsRead('a');
    repository.saveGate!.complete();
    await Future.wait([first, second]);

    expect(repository.markAsReadCalls, 1);
  });

  test('mark all read rolls every notice back on failure', () async {
    await load();
    repository.failSaves = true;

    expect(await controller().markAllAsRead(), isFalse);
    expect(unread(), 2);
    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    expect(isRead('c'), isTrue);
  });

  test('mark all read succeeds', () async {
    await load();
    expect(await controller().markAllAsRead(), isTrue);
    expect(unread(), 0);
  });

  test('a failed refresh keeps the current list', () async {
    await load();
    repository.failLoads = true;

    expect(await controller().refresh(), isFalse);
    expect(container.read(noticesControllerProvider).hasValue, isTrue);
  });

  test('retry recovers from the error state', () async {
    repository.failLoads = true;
    container.listen(noticesControllerProvider, (_, _) {});
    await expectLater(
      container.read(noticesControllerProvider.future),
      throwsA(anything),
    );
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    repository.failLoads = false;
    await controller().retry();
    expect(container.read(noticesControllerProvider).hasValue, isTrue);
  });
}
