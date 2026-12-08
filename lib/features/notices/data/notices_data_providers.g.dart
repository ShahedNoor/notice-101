// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mockNoticesServer)
final mockNoticesServerProvider = MockNoticesServerProvider._();

final class MockNoticesServerProvider
    extends
        $FunctionalProvider<
          MockNoticesServer,
          MockNoticesServer,
          MockNoticesServer
        >
    with $Provider<MockNoticesServer> {
  MockNoticesServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticesServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticesServerHash();

  @$internal
  @override
  $ProviderElement<MockNoticesServer> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockNoticesServer create(Ref ref) {
    return mockNoticesServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticesServer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticesServer>(value),
    );
  }
}

String _$mockNoticesServerHash() => r'd86344e9592f2d38e109a8ecd6e74fdc677455b6';

@ProviderFor(noticesDio)
final noticesDioProvider = NoticesDioProvider._();

final class NoticesDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticesDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticesDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticesDioHash() => r'87c33b98c0f118bef5d5cf2587b9ad64fe1b8e2b';

@ProviderFor(noticesRepositoryImpl)
final noticesRepositoryImplProvider = NoticesRepositoryImplProvider._();

final class NoticesRepositoryImplProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  NoticesRepositoryImplProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryImplProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryImplHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepositoryImpl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryImplHash() =>
    r'5fa83e073e0631553f56e23ce3c37b837c388dab';
