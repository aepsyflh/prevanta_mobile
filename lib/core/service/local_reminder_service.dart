import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:prevanta_mobile/core/config/notification_config.dart';
import 'package:prevanta_mobile/core/service/notification_preference_service.dart';

typedef NotificationTapHandler = void Function(Map<String, dynamic> payload);

class LocalReminderService {
  LocalReminderService._();
  static final LocalReminderService instance = LocalReminderService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final NotificationPreferenceService _prefs = NotificationPreferenceService.instance;

  bool _initialized = false;
  bool _timezoneInitialized = false;
  NotificationTapHandler? _onTapHandler;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> initialize({NotificationTapHandler? onTap}) async {
    if (onTap != null) {
      _onTapHandler = onTap;
    }
    if (_initialized) return;

    await _ensureTimezoneInitialized();

    const androidInit = AndroidInitializationSettings(NotificationConfig.androidSmallIcon);
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final parsed = decodePayload(response.payload);
          if (parsed != null) {
            _onTapHandler?.call(parsed);
          }
        },
      );

      if (_isAndroid) {
        await ensureAndroidChannelsCreated();
      }

      _initialized = true;
    } catch (e) {
      debugPrint('LocalReminderService.initialize error: $e');
    }
  }

  void setTapHandler(NotificationTapHandler handler) {
    _onTapHandler = handler;
  }

  Future<void> _ensureTimezoneInitialized() async {
    if (_timezoneInitialized) return;
    tz_data.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    _timezoneInitialized = true;
  }

  /// Membuat seluruh 3 channel Android (Importance.max + suara kustom masing-masing).
  Future<void> ensureAndroidChannelsCreated() async {
    if (!_isAndroid) return;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;

    for (final preset in NotificationSoundPreset.values) {
      final channel = AndroidNotificationChannel(
        preset.androidChannelId,
        preset.androidChannelName,
        description: 'Pop-up pengingat kegiatan Posyandu (${preset.label})',
        importance: Importance.max,
        playSound: true,
        sound: preset.androidRawSound != null
            ? RawResourceAndroidNotificationSound(preset.androidRawSound!)
            : null,
        enableVibration: true,
        ledColor: NotificationConfig.accentColor,
      );
      await androidPlugin.createNotificationChannel(channel);
    }
  }

  Future<bool> requestPermission() async {
    await initialize();
    if (_isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return (await androidPlugin?.requestNotificationsPermission()) ?? true;
    }
    if (_isIOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return (await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true)) ??
          true;
    }
    return true;
  }

  Future<bool> areNotificationsEnabled() async {
    await initialize();
    if (_isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return (await androidPlugin?.areNotificationsEnabled()) ?? true;
    }
    return true;
  }

  Future<Map<String, dynamic>?> getLaunchPayload() async {
    await initialize();
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        return decodePayload(details?.notificationResponse?.payload);
      }
    } catch (e) {
      debugPrint('getLaunchPayload error: $e');
    }
    return null;
  }

  NotificationDetails _buildDetails(
    NotificationSoundPreset preset, {
    required String title,
    required String body,
  }) {
    final androidDetails = AndroidNotificationDetails(
      preset.androidChannelId,
      preset.androidChannelName,
      channelDescription: 'Pop-up pengingat jadwal Posyandu Prevanta',
      importance: Importance.max,
      priority: Priority.max,
      icon: NotificationConfig.androidSmallIcon,
      color: NotificationConfig.accentColor,
      playSound: true,
      sound: preset.androidRawSound != null
          ? RawResourceAndroidNotificationSound(preset.androidRawSound!)
          : null,
      enableVibration: true,
      visibility: NotificationVisibility.public,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: 'Prevanta Posyandu',
      ),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      sound: preset.iosSoundFile,
    );

    return NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  /// Menampilkan pop-up heads-up instan (digunakan saat FCM Foreground & tombol Tes).
  Future<void> showHeadsUp({
    required int id,
    required String title,
    required String body,
    required Map<String, dynamic> payloadData,
    NotificationSoundPreset? soundOverride,
  }) async {
    await initialize();
    final preset = soundOverride ?? await _prefs.getSoundPreset();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _buildDetails(preset, title: title, body: body),
      payload: jsonEncode(payloadData),
    );
  }

  /// Tes pop-up & suara kustom langsung dari halaman Pengaturan Notifikasi.
  Future<void> showTestNotification({
    NotificationSoundPreset? soundOverride,
    String targetRoute = '/ortu/notifikasi',
  }) async {
    final preset = soundOverride ?? await _prefs.getSoundPreset();
    await showHeadsUp(
      id: NotificationConfig.testNotificationId,
      title: 'Tes Pengingat Posyandu Prevanta',
      body: 'Pop-up dan suara "${preset.label}" aktif! Anda siap menerima pengingat kegiatan Posyandu.',
      soundOverride: preset,
      payloadData: {
        'type': 'local_test',
        'jadwal_id': '0',
        'route': targetRoute,
      },
    );
  }

  /// Menjadwalkan tes pengingat lokal +N detik untuk simulasi mode offline / background.
  Future<void> scheduleDebugReminderInSeconds({
    int seconds = 15,
    NotificationSoundPreset? soundOverride,
    String targetRoute = '/ortu/notifikasi',
  }) async {
    await initialize();
    final preset = soundOverride ?? await _prefs.getSoundPreset();
    final scheduledAt = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));

    const title = 'Simulasi Pengingat Posyandu (Offline-Safe)';
    const body =
        'Ini contoh pengingat lokal terjadwal yang tetap berbunyi meski aplikasi ditutup atau offline.';

    await _plugin.zonedSchedule(
      id: NotificationConfig.testNotificationId + 1,
      title: title,
      body: body,
      scheduledDate: scheduledAt,
      notificationDetails: _buildDetails(preset, title: title, body: body),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: jsonEncode({
        'type': 'local_debug_reminder',
        'jadwal_id': '0',
        'route': targetRoute,
      }),
    );
  }

  /// Membatalkan seluruh 3 slot reminder lokal (H-3, H-1, Hari-H) untuk 1 jadwal.
  Future<void> cancelForJadwal(int jadwalId) async {
    if (jadwalId <= 0) return;
    await initialize();
    for (final notifId in NotificationConfig.scheduledIdsForJadwal(jadwalId)) {
      await _plugin.cancel(id: notifId);
    }
    final map = await _prefs.getScheduledJadwalMap();
    if (map.remove('$jadwalId') != null) {
      await _prefs.saveScheduledJadwalMap(map);
    }
  }

  /// Membatalkan satu slot tertentu (dipakai saat FCM reminder masuk agar tidak dobel).
  Future<void> cancelNotificationById(int notifId) async {
    if (notifId <= 0) return;
    await initialize();
    await _plugin.cancel(id: notifId);
  }

  /// Sinkronisasi Diff & Reconcile penuh terhadap daftar jadwal aktif dari server.
  Future<void> syncWithActiveSchedules(
    List<ReminderScheduleItem> activeItems, {
    required String targetRoute,
    bool forceReschedule = false,
  }) async {
    await initialize();
    final soundPreset = await _prefs.getSoundPreset();
    final reminderPrefs = await _prefs.getReminderPreferences();
    final existingMap = await _prefs.getScheduledJadwalMap();

    final activeById = <String, ReminderScheduleItem>{
      for (final item in activeItems)
        if (item.id > 0) '${item.id}': item,
    };

    // 1. Batalkan semua jadwal yang sudah dihapus / dibatalkan / lewat dari server
    for (final oldIdStr in existingMap.keys.toList()) {
      if (!activeById.containsKey(oldIdStr)) {
        final oldId = int.tryParse(oldIdStr) ?? 0;
        if (oldId > 0) {
          for (final notifId in NotificationConfig.scheduledIdsForJadwal(oldId)) {
            await _plugin.cancel(id: notifId);
          }
        }
      }
    }

    // 2. Jadwalkan baru atau reschedule bila signature berubah / preferensi berubah
    final nextMap = <String, String>{};
    final now = tz.TZDateTime.now(tz.local);

    for (final entry in activeById.entries) {
      final idStr = entry.key;
      final item = entry.value;
      final sig = '${item.signature}|${soundPreset.key}|${jsonEncode(reminderPrefs.toJson())}';
      nextMap[idStr] = sig;

      if (!forceReschedule && existingMap[idStr] == sig) {
        continue; // Tidak ada perubahan, hemat baterai
      }

      // Bersihkan slot lama jadwal ini terlebih dahulu
      for (final notifId in NotificationConfig.scheduledIdsForJadwal(item.id)) {
        await _plugin.cancel(id: notifId);
      }

      final eventDate = item.tanggalDate;
      if (eventDate == null) continue;

      final stages = <int, tz.TZDateTime>{
        if (reminderPrefs.h3)
          NotificationConfig.stageH3: tz.TZDateTime(
            tz.local,
            eventDate.year,
            eventDate.month,
            eventDate.day,
            8,
            0,
          ).subtract(const Duration(days: 3)),
        if (reminderPrefs.h1)
          NotificationConfig.stageH1: tz.TZDateTime(
            tz.local,
            eventDate.year,
            eventDate.month,
            eventDate.day,
            19,
            0,
          ).subtract(const Duration(days: 1)),
        if (reminderPrefs.hariH)
          NotificationConfig.stageHariH: tz.TZDateTime(
            tz.local,
            eventDate.year,
            eventDate.month,
            eventDate.day,
            6,
            30,
          ),
      };

      for (final stageEntry in stages.entries) {
        final stageCode = stageEntry.key;
        final scheduledAt = stageEntry.value;
        if (!scheduledAt.isAfter(now)) continue;

        final copy = NotificationConfig.buildReminderCopy(item, stageCode);
        final notifId = NotificationConfig.deterministicId(item.id, stageCode);

        await _plugin.zonedSchedule(
          id: notifId,
          title: copy.title,
          body: copy.body,
          scheduledDate: scheduledAt,
          notificationDetails: _buildDetails(
            soundPreset,
            title: copy.title,
            body: copy.body,
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: jsonEncode({
            'type': copy.type,
            'jadwal_id': '${item.id}',
            'notif_id': '$notifId',
            'route': targetRoute,
          }),
        );
      }
    }

    await _prefs.saveScheduledJadwalMap(nextMap);
    await _prefs.setLastSyncMs(DateTime.now().millisecondsSinceEpoch);
  }

  Future<int> getPendingCount() async {
    await initialize();
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending.length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> cancelAll() async {
    await initialize();
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAll error: $e');
    }
    await _prefs.clearScheduledJadwalMap();
  }

  Map<String, dynamic>? decodePayload(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return null;
  }
}