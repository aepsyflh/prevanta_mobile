import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prevanta_mobile/core/config/notification_config.dart';

class NotificationPreferenceService {
  NotificationPreferenceService._();
  static final NotificationPreferenceService instance = NotificationPreferenceService._();

  static const String _soundPresetKey = 'notif_sound_preset';
  static const String _reminderPrefsKey = 'notif_reminder_prefs';
  static const String _scheduledMapKey = 'notif_scheduled_jadwal_map';
  static const String _shownKeysKey = 'notif_shown_keys';
  static const String _prePromptShownKey = 'notif_preprompt_shown';
  static const String _lastSyncMsKey = 'notif_last_sync_ms';
  static const String _lastFcmTokenKey = 'notif_last_fcm_token';

  Future<NotificationSoundPreset> getSoundPreset() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationSoundPreset.fromKey(prefs.getString(_soundPresetKey));
  }

  Future<void> setSoundPreset(NotificationSoundPreset preset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_soundPresetKey, preset.key);
  }

  Future<ReminderPreferences> getReminderPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reminderPrefsKey);
    if (raw == null || raw.isEmpty) return const ReminderPreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return ReminderPreferences.fromJson(decoded);
      }
    } catch (_) {}
    return const ReminderPreferences();
  }

  Future<void> setReminderPreferences(ReminderPreferences value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reminderPrefsKey, jsonEncode(value.toJson()));
  }

  Future<Map<String, String>> getScheduledJadwalMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scheduledMapKey);
    if (raw == null || raw.isEmpty) return <String, String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return <String, String>{};
  }

  Future<void> saveScheduledJadwalMap(Map<String, String> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scheduledMapKey, jsonEncode(map));
  }

  Future<void> clearScheduledJadwalMap() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scheduledMapKey);
    await prefs.remove(_lastSyncMsKey);
  }

  /// Cek & catat notif_key agar push + lokal tidak tampil ganda (dibatasi 100 entri terakhir).
  Future<bool> markAndCheckAlreadyShown(String notifKey) async {
    if (notifKey.trim().isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    final list = List<String>.from(prefs.getStringList(_shownKeysKey) ?? const []);
    if (list.contains(notifKey)) {
      return true;
    }
    list.add(notifKey);
    if (list.length > 100) {
      list.removeRange(0, list.length - 100);
    }
    await prefs.setStringList(_shownKeysKey, list);
    return false;
  }

  Future<bool> hasShownPrePrompt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prePromptShownKey) ?? false;
  }

  Future<void> markPrePromptShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prePromptShownKey, true);
  }

  Future<int> getLastSyncMs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lastSyncMsKey) ?? 0;
  }

  Future<void> setLastSyncMs(int ms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSyncMsKey, ms);
  }

  Future<String?> getLastFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastFcmTokenKey);
  }

  Future<void> setLastFcmToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_lastFcmTokenKey);
    } else {
      await prefs.setString(_lastFcmTokenKey, token);
    }
  }
}