import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves read flags on the device, so they survive an app restart even
/// though the mock server forgets them.
class ReadStateStore {
  const ReadStateStore(this._prefs);

  static const _key = 'notice_read_state';

  final SharedPreferences _prefs;

  Map<String, bool> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).cast<String, bool>();
  }

  Future<void> save(Map<String, bool> changes) async {
    await _prefs.setString(_key, jsonEncode({...load(), ...changes}));
  }
}
