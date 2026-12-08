import 'package:dio/dio.dart';

import 'notice_dto.dart';

/// Thin HTTP client for the notices endpoints.
class NoticesApi {
  const NoticesApi(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markAsRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markAsUnread(String id) =>
      _dio.post<void>('/notices/$id/unread');

  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data!['updated'] as int;
  }
}
