import 'package:shared_preferences/shared_preferences.dart';

class PinService {
  static const _keyPin = 'app_pin';
  static const _keyLastActive = 'last_active';
  static const _timeoutMinutes = 30;

  // FIRS TIME
  static Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPin);
  }

  static Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPin, pin);
  }

  // ACTIVE CALL WJEN ON FOREGROUND
  static Future<void> updateLastActive() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        _keyLastActive, DateTime.now().millisecondsSinceEpoch);
  }

  // 30 MINS
  static Future<bool> isSessionExpired() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_keyLastActive);
    if (last == null) return true;
    final diff = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(last));
    return diff.inMinutes >= _timeoutMinutes;
  }

  static Future<void> clearLastActive() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastActive);
  }
}