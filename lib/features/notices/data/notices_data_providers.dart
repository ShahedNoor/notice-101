import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/notices_repository.dart';
import 'mock/mock_notices_adapter.dart';
import 'mock/mock_notices_server.dart';
import 'notices_api.dart';
import 'notices_repository_impl.dart';
import 'read_state_store.dart';

part 'notices_data_providers.g.dart';

@Riverpod(keepAlive: true)
MockNoticesServer mockNoticesServer(Ref ref) => MockNoticesServer(
  loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
);

@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  final debug = ref.read(debugSwitchesControllerProvider.notifier);
  return Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..httpClientAdapter = MockNoticesAdapter(
      server: ref.watch(mockNoticesServerProvider),
      switches: MockFailureSwitches(
        failNextLoad: debug.consumeFailNextLoad,
        failNextSave: debug.consumeFailNextSave,
        emptyNextLoad: debug.consumeEmptyNextLoad,
      ),
    );
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepositoryImpl(Ref ref) => NoticesRepositoryImpl(
  api: NoticesApi(ref.watch(noticesDioProvider)),
  store: ReadStateStore(ref.watch(sharedPreferencesProvider)),
);
