import 'dart:convert';

/// A tiny in-memory "backend". It loads the seed JSON once and keeps the
/// read flags in memory, so after a successful read the next GET returns the
/// new state. It knows nothing about Dio or Flutter widgets.
class MockNoticesServer {
  MockNoticesServer({required this._loadSeed, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadSeed;
  final DateTime Function() _clock;

  List<Map<String, dynamic>>? _notices;

  Future<List<Map<String, dynamic>>> _db() async {
    if (_notices != null) return _notices!;
    final seed = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final now = _clock();
    _notices =
        [
          for (final raw
              in (seed['notices'] as List).cast<Map<String, dynamic>>())
            _withTimestamp(raw, now),
        ]..sort(
          (a, b) => (b['published_at'] as String).compareTo(
            a['published_at'] as String,
          ),
        );
    return _notices!;
  }

  /// The seed only has a time of day plus `day_offset`, so the demo always
  /// looks fresh. Here it becomes a full ISO-8601 timestamp.
  Map<String, dynamic> _withTimestamp(Map<String, dynamic> raw, DateTime now) {
    final parts = (raw['published_at'] as String)
        .split(':')
        .map(int.parse)
        .toList();
    final offset = (raw['day_offset'] as int?) ?? 0;
    var at = DateTime(
      now.year,
      now.month,
      now.day - offset,
      parts[0],
      parts[1],
      parts[2],
    );
    // A notice can't be published in the future: move it back a day.
    if (at.isAfter(now)) at = at.subtract(const Duration(days: 1));
    return {...raw..remove('day_offset'), 'published_at': at.toIso8601String()};
  }

  /// GET /notices and GET /notices?filter=unread
  Future<Map<String, dynamic>> getNotices({bool unreadOnly = false}) async {
    final all = await _db();
    final notices = unreadOnly ? all.where((n) => n['is_read'] == false) : all;
    return {
      'server_time': _clock().toIso8601String(),
      'notices': [for (final n in notices) Map<String, dynamic>.of(n)],
    };
  }

  /// POST /notices/{id}/read and /notices/{id}/unread
  Future<Map<String, dynamic>?> setRead(
    String id, {
    required bool isRead,
  }) async {
    final all = await _db();
    final index = all.indexWhere((n) => n['id'] == id);
    if (index == -1) return null;
    all[index] = {...all[index], 'is_read': isRead};
    return {'id': id, 'is_read': isRead};
  }

  /// POST /notices/read-all
  Future<Map<String, dynamic>> readAll() async {
    final all = await _db();
    var updated = 0;
    for (var i = 0; i < all.length; i++) {
      if (all[i]['is_read'] == false) {
        all[i] = {...all[i], 'is_read': true};
        updated++;
      }
    }
    return {'updated': updated};
  }
}
