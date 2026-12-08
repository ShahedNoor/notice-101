import 'dart:convert';
import 'dart:io' show InternetAddress;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'mock_notices_server.dart';

/// Debug hooks the adapter asks before answering. Each returns true once.
class MockFailureSwitches {
  const MockFailureSwitches({
    required this.failNextLoad,
    required this.failNextSave,
    required this.emptyNextLoad,
  });

  final bool Function() failNextLoad;
  final bool Function() failNextSave;
  final bool Function() emptyNextLoad;

  static final none = MockFailureSwitches(
    failNextLoad: () => false,
    failNextSave: () => false,
    emptyNextLoad: () => false,
  );
}

/// Plugs [MockNoticesServer] into Dio, so the app talks to it through real
/// HTTP-style requests and the repository code would not change for a real API.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this._server,
    MockFailureSwitches? switches,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 600),
    this.checkConnectivity = !kIsWeb,
  }) : _switches = switches ?? MockFailureSwitches.none;

  final MockNoticesServer _server;
  final MockFailureSwitches _switches;
  final Duration loadDelay;
  final Duration saveDelay;

  /// When true, requests fail if the device has no internet, so turning off
  /// Wi-Fi shows the error state like a real API would.
  final bool checkConnectivity;

  static final _readPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    final isLoad = options.method == 'GET';
    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);

    if (checkConnectivity && !await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    if (isLoad && path == '/notices') {
      if (_switches.failNextLoad()) return _error(503);
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      var body = await _server.getNotices(unreadOnly: unreadOnly);
      // To see the empty state, use the debug switch, or comment out the
      // line above and uncomment the line below.
      // body = {'server_time': DateTime.now().toIso8601String(), 'notices': []};
      if (_switches.emptyNextLoad()) body = {...body, 'notices': <Object>[]};
      return _json(body);
    }

    if (options.method == 'POST') {
      if (_switches.failNextSave()) return _error(503);
      if (path == '/notices/read-all') return _json(await _server.readAll());
      final match = _readPath.firstMatch(path);
      if (match != null) {
        final result = await _server.setRead(
          match.group(1)!,
          isRead: match.group(2) == 'read',
        );
        return result == null ? _error(404) : _json(result);
      }
    }
    return _error(404);
  }

  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  ResponseBody _json(Map<String, dynamic> body) => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  ResponseBody _error(int status) => ResponseBody.fromString(
    jsonEncode({'error': 'mock_failure'}),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
