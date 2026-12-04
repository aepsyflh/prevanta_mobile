import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/config/notification_config.dart';
import 'package:prevanta_mobile/core/service/local_reminder_service.dart';
import 'package:prevanta_mobile/core/service/notification_preference_service.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/service/kader_notifikasi_service.dart';

/// Top-level background handler FCM (wajib @pragma('vm:entry-point')).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background init error: $e');
  }
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final LocalReminderService _local = LocalReminderService.instance;
  final NotificationPreferenceService _prefs = NotificationPreferenceService.instance;

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  bool _firebaseReady = false;
  Map<String, dynamic>? _pendingNavigationPayload;

  bool get _isSupportedMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _platformName {
    if (kIsWeb) return 'web';
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }

  /// Role yang menerima pengingat acara Posyandu (Orang Tua & Kader).
  bool isReminderRole(String? role) {
    final r = (role ?? '').trim().toLowerCase();
    return r == 'orang_tua' || r == 'orangtua' || r == 'kader';
  }

  String routeForRole(String? role) {
    final r = (role ?? '').trim().toLowerCase();
    return r == 'kader' ? AppRoutes.kaderJadwal : AppRoutes.ortuNotifikasi;
  }

  /// Dipanggil satu kali di main.dart sebelum runApp().
  Future<void> initialize({required GlobalKey<NavigatorState> navigatorKey}) async {
    _navigatorKey = navigatorKey;
    if (_initialized) return;

    await _local.initialize(onTap: handleNotificationTap);

    if (_isSupportedMobile) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp();
        }
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

        await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

        // 1. Listener pesan masuk saat aplikasi sedang terbuka (Foreground)
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // 2. Listener saat user mengetuk pop-up ketika app di Background
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
          handleNotificationTap(msg.data);
        });

        // 3. Token refresh otomatis dari FCM
        FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) {
          unawaited(_prefs.setLastFcmToken(newToken));
          if (AuthService.isAuthenticated) {
            unawaited(syncDeviceTokenWithServer(overrideToken: newToken));
          }
        });

        // 4. Cek apakah app dibuka dari ketukan pop-up saat Terminated
        final initialMsg = await FirebaseMessaging.instance.getInitialMessage();
        if (initialMsg != null) {
          _pendingNavigationPayload = Map<String, dynamic>.from(initialMsg.data);
        }

        _firebaseReady = true;
      } catch (e) {
        debugPrint('PushNotificationService Firebase init warning: $e');
      }
    }

    // Cek juga apakah app dibuka dari ketukan Local Notification saat Terminated
    final launchPayload = await _local.getLaunchPayload();
    if (launchPayload != null) {
      _pendingNavigationPayload ??= launchPayload;
    }

    _initialized = true;
  }

  /// Panggil setelah SplashScreen selesai navigasi ke Dashboard agar deep-link tidak tertimpa.
  void consumePendingNavigationIfAny() {
    final payload = _pendingNavigationPayload;
    if (payload == null) return;
    _pendingNavigationPayload = null;
    Future.delayed(const Duration(milliseconds: 350), () {
      handleNotificationTap(payload);
    });
  }

  Future<bool> requestPermissionAndSync() async {
    bool granted = await _local.requestPermission();
    if (_firebaseReady) {
      try {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        granted = granted &&
            (settings.authorizationStatus == AuthorizationStatus.authorized ||
                settings.authorizationStatus == AuthorizationStatus.provisional);
      } catch (e) {
        debugPrint('FCM requestPermission error: $e');
      }
    }
    if (AuthService.isAuthenticated) {
      unawaited(syncDeviceTokenWithServer());
      unawaited(syncSchedulesFromApi(force: true));
    }
    return granted;
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = Map<String, dynamic>.from(message.data);
    final type = (data['type'] ?? '').toString();
    final jadwalId = int.tryParse('${data['jadwal_id'] ?? 0}') ?? 0;
    final notifKey = (data['notif_key'] ?? '').toString();
    final notifId = int.tryParse('${data['notif_id'] ?? 0}') ??
        (DateTime.now().millisecondsSinceEpoch % 100000);

    // Anti-duplikat: jika sudah tampil, lewati
    if (notifKey.isNotEmpty) {
      final alreadyShown = await _prefs.markAndCheckAlreadyShown(notifKey);
      if (alreadyShown) return;
    }

    // Jika jadwal dibatalkan -> segera hapus seluruh local reminder jadwal tersebut
    if (type == 'jadwal_cancelled' && jadwalId > 0) {
      await _local.cancelForJadwal(jadwalId);
    } else if (type.startsWith('reminder_') && notifId > 0) {
      // Jika FCM reminder datang lebih dulu, batalkan slot lokal yang identik agar tidak dobel
      await _local.cancelNotificationById(notifId);
    }

    final title = message.notification?.title ??
        data['title']?.toString() ??
        'Pengingat Posyandu Prevanta';
    final body = message.notification?.body ??
        data['body']?.toString() ??
        'Ada informasi jadwal kegiatan Posyandu terbaru.';

    await _local.showHeadsUp(
      id: notifId,
      title: title,
      body: body,
      payloadData: data,
    );

    // Sinkronkan ulang jadwal lokal di latar belakang saat ada jadwal baru/diubah/dibatalkan
    if (type == 'jadwal_baru' || type == 'jadwal_diubah' || type == 'jadwal_cancelled') {
      unawaited(syncSchedulesFromApi(force: true));
    } else if (type == 'pengukuran_ditolak') {
      unawaited(
        KaderNotifikasiService().fetchNotifications(silent: true, force: true),
      );
    }
  }

  void handleNotificationTap(Map<String, dynamic> payload) {
    final nav = _navigatorKey?.currentState;
    if (nav == null || !AuthService.isAuthenticated) {
      _pendingNavigationPayload = payload;
      return;
    }

    final jadwalId = int.tryParse('${payload['jadwal_id'] ?? 0}') ?? 0;
    final type = (payload['type'] ?? '').toString();
    final isCancelled = type == 'jadwal_cancelled';

    if (isCancelled && jadwalId > 0) {
      unawaited(_local.cancelForJadwal(jadwalId));
    }

    final role = AuthService.currentUser?.role;
    final normalizedRole = (role ?? '').trim().toLowerCase();
    final String route;
    if (type == 'pengukuran_ditolak' && normalizedRole == 'kader') {
      route = AppRoutes.kaderNotifikasi;
    } else if (payload['route']?.toString().trim().isNotEmpty == true) {
      route = payload['route'].toString().trim();
    } else {
      route = routeForRole(role);
    }

    nav.pushNamed(
      route,
      arguments: {
        'highlightJadwalId': jadwalId > 0 ? jadwalId : null,
        'isCancelledNotice': isCancelled,
      },
    );
  }

  /// Daftarkan atau perbarui FCM token perangkat ke backend Laravel.
  Future<void> syncDeviceTokenWithServer({String? overrideToken}) async {
    if (!AuthService.isAuthenticated) return;
    if (!isReminderRole(AuthService.currentUser?.role)) return;

    String? fcmToken = overrideToken;
    if ((fcmToken == null || fcmToken.isEmpty) && _firebaseReady) {
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        debugPrint('FCM getToken error: $e');
      }
    }

    if (fcmToken == null || fcmToken.isEmpty) return;
    await _prefs.setLastFcmToken(fcmToken);

    final sound = await _prefs.getSoundPreset();
    final reminderPrefs = await _prefs.getReminderPreferences();

    try {
      await http
          .post(
            Uri.parse(ApiConfig.deviceTokens),
            headers: ApiConfig.headers(token: AuthService.currentToken),
            body: jsonEncode({
              'fcm_token': fcmToken,
              'platform': _platformName,
              'device_name': 'flutter-$_platformName',
              'preferred_sound': sound.key,
              'reminder_preferences': reminderPrefs.toJson(),
            }),
          )
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('syncDeviceTokenWithServer error: $e');
    }
  }

  /// Sinkronkan perubahan suara kustom & toggle pengingat ke server + reschedule lokal.
  Future<void> updatePreferencesAndResync({
    NotificationSoundPreset? soundPreset,
    ReminderPreferences? reminderPrefs,
  }) async {
    if (soundPreset != null) {
      await _prefs.setSoundPreset(soundPreset);
    }
    if (reminderPrefs != null) {
      await _prefs.setReminderPreferences(reminderPrefs);
    }

    final activeSound = await _prefs.getSoundPreset();
    final activePrefs = await _prefs.getReminderPreferences();
    final fcmToken = await _prefs.getLastFcmToken();

    if (AuthService.isAuthenticated) {
      try {
        await http
            .patch(
              Uri.parse(ApiConfig.deviceTokenPreferences),
              headers: ApiConfig.headers(token: AuthService.currentToken),
              body: jsonEncode({
                if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
                'preferred_sound': activeSound.key,
                'reminder_preferences': activePrefs.toJson(),
              }),
            )
            .timeout(const Duration(seconds: 8));
      } catch (e) {
        debugPrint('updatePreferencesAndResync API error: $e');
      }
    }

    await syncSchedulesFromApi(force: true);
  }

  /// Cabut token FCM dari server & batalkan semua reminder lokal saat Logout / sesi 401.
  Future<void> unregisterOnLogout({String? authToken}) async {
    final tokenToUse = authToken ?? AuthService.currentToken;
    String? fcmToken = await _prefs.getLastFcmToken();
    if ((fcmToken == null || fcmToken.isEmpty) && _firebaseReady) {
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (_) {}
    }

    if (tokenToUse != null &&
        tokenToUse.isNotEmpty &&
        fcmToken != null &&
        fcmToken.isNotEmpty) {
      try {
        await http
            .delete(
              Uri.parse(ApiConfig.deviceTokens),
              headers: ApiConfig.headers(token: tokenToUse),
              body: jsonEncode({'fcm_token': fcmToken}),
            )
            .timeout(const Duration(seconds: 6));
      } catch (e) {
        debugPrint('unregisterOnLogout error: $e');
      }
    }

    await _local.cancelAll();
  }

  /// Ambil jadwal aktif dari API sesuai role (Orang Tua / Kader) lalu jalankan Diff & Reconcile.
  Future<void> syncSchedulesFromApi({bool force = false}) async {
    if (!AuthService.isAuthenticated) return;
    final role = AuthService.currentUser?.role;
    if (!isReminderRole(role)) return;

    // Throttle 15 menit jika bukan forced sync (contoh: saat app resume)
    if (!force) {
      final lastMs = await _prefs.getLastSyncMs();
      final elapsed = DateTime.now().millisecondsSinceEpoch - lastMs;
      if (elapsed < const Duration(minutes: 15).inMilliseconds) {
        return;
      }
    }

    final normalizedRole = (role ?? '').trim().toLowerCase();
    final endpoint = normalizedRole == 'kader' ? ApiConfig.kaderJadwal : ApiConfig.ortuJadwal;

    try {
      final response = await http
          .get(
            Uri.parse(endpoint),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body);
      final data = body['data'] as Map<String, dynamic>? ?? {};

      final rawMendatang = data['jadwal_mendatang'] as List? ?? const [];
      final rawHariIni = data['jadwal_hari_ini'] as List? ?? const [];

      final byId = <int, ReminderScheduleItem>{};
      for (final raw in [...rawHariIni, ...rawMendatang]) {
        if (raw is Map<String, dynamic>) {
          final item = ReminderScheduleItem.fromJson(raw);
          if (item.id > 0) byId[item.id] = item;
        }
      }

      await _local.syncWithActiveSchedules(
        byId.values.toList(),
        targetRoute: routeForRole(role),
        forceReschedule: force,
      );
    } catch (e) {
      debugPrint('syncSchedulesFromApi error: $e');
    }
  }

  /// Memanggil endpoint POST /api/notifikasi/test untuk uji penuh Laravel -> FCM -> HP.
  Future<({bool success, String message})> sendServerTestPush() async {
    if (!AuthService.isAuthenticated) {
      return (success: false, message: 'Silakan login terlebih dahulu.');
    }

    // Pastikan token perangkat tersinkron dulu sebelum menembak tes
    await syncDeviceTokenWithServer();
    final fcmToken = await _prefs.getLastFcmToken();

    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.notifikasiTest),
            headers: ApiConfig.headers(token: AuthService.currentToken),
            body: jsonEncode({
              if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return (
        success: response.statusCode == 200 && body['success'] == true,
        message: (body['message'] ?? 'Permintaan tes push selesai.').toString(),
      );
    } catch (e) {
      return (
        success: false,
        message: 'Gagal terhubung ke server Laravel untuk tes push ($e).',
      );
    }
  }
}