import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/kader_rejection_notification.dart';

class KaderNotifikasiListResult {
  final bool success;
  final List<KaderRejectionNotification> notifications;
  final int totalCount;
  final int unreadCount;
  final String? message;

  const KaderNotifikasiListResult({
    required this.success,
    required this.notifications,
    required this.totalCount,
    required this.unreadCount,
    this.message,
  });
}

class KaderNotifikasiActionResult {
  final bool success;
  final String message;
  final int? statusCode;
  final int? remainingCount;
  final int? unreadCount;

  const KaderNotifikasiActionResult({
    required this.success,
    required this.message,
    this.statusCode,
    this.remainingCount,
    this.unreadCount,
  });
}

/// Service singleton & state holder terpusat untuk Notifikasi Penolakan Kader.
/// Menggunakan ValueNotifier agar seluruh instance KaderHeader di IndexedStack selalu sinkron.
class KaderNotifikasiService {
  static final KaderNotifikasiService _instance =
      KaderNotifikasiService._internal();
  factory KaderNotifikasiService() => _instance;
  KaderNotifikasiService._internal();

  static const Duration _refreshThrottle = Duration(seconds: 15);

  final ValueNotifier<List<KaderRejectionNotification>> notificationsNotifier =
      ValueNotifier<List<KaderRejectionNotification>>(const []);
  final ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);

  DateTime? _lastFetchedAt;
  http.Client? _overrideClient;

  @visibleForTesting
  void setHttpClientForTesting(http.Client? client) {
    _overrideClient = client;
  }

  @visibleForTesting
  void setStateForTesting({
    required List<KaderRejectionNotification> notifications,
    int? unreadCount,
  }) {
    notificationsNotifier.value = List.unmodifiable(notifications);
    unreadCountNotifier.value =
        unreadCount ?? notifications.where((n) => n.isUnread).length;
    _lastFetchedAt = DateTime.now();
  }

  bool get _isKaderAuthenticated {
    final role = (AuthService.currentUser?.role ?? '').trim().toLowerCase();
    return AuthService.isAuthenticated && role == 'kader';
  }

  /// Mengambil daftar notifikasi penolakan dari GET /api/kader/notifikasi.
  Future<KaderNotifikasiListResult> fetchNotifications({
    bool silent = false,
    bool force = false,
  }) async {
    if (!_isKaderAuthenticated) {
      return const KaderNotifikasiListResult(
        success: false,
        notifications: [],
        totalCount: 0,
        unreadCount: 0,
        message: 'Hanya akun Kader yang dapat mengakses notifikasi penolakan.',
      );
    }

    if (!force &&
        _lastFetchedAt != null &&
        DateTime.now().difference(_lastFetchedAt!) < _refreshThrottle) {
      final cached = notificationsNotifier.value;
      return KaderNotifikasiListResult(
        success: true,
        notifications: cached,
        totalCount: cached.length,
        unreadCount: unreadCountNotifier.value,
      );
    }

    if (!silent) {
      isLoadingNotifier.value = true;
    }

    final client = _overrideClient ?? http.Client();
    final shouldCloseClient = _overrideClient == null;

    try {
      final res = await client
          .get(
            Uri.parse(ApiConfig.kaderNotifikasi),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = _tryDecodeMap(res.body);

      if (res.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : const <String, dynamic>{};
        final rawList = data['notifications'];
        final items = rawList is List
            ? rawList
                .whereType<Map<String, dynamic>>()
                .map(KaderRejectionNotification.fromJson)
                .toList()
            : <KaderRejectionNotification>[];

        final unread = (data['unread_count'] as num?)?.toInt() ??
            items.where((n) => n.isUnread).length;
        final total = (data['total_count'] as num?)?.toInt() ?? items.length;

        notificationsNotifier.value = List.unmodifiable(items);
        unreadCountNotifier.value = unread;
        _lastFetchedAt = DateTime.now();

        return KaderNotifikasiListResult(
          success: true,
          notifications: items,
          totalCount: total,
          unreadCount: unread,
        );
      }

      return KaderNotifikasiListResult(
        success: false,
        notifications: notificationsNotifier.value,
        totalCount: notificationsNotifier.value.length,
        unreadCount: unreadCountNotifier.value,
        message: decoded['message']?.toString() ??
            'Gagal memuat notifikasi penolakan.',
      );
    } catch (_) {
      return KaderNotifikasiListResult(
        success: false,
        notifications: notificationsNotifier.value,
        totalCount: notificationsNotifier.value.length,
        unreadCount: unreadCountNotifier.value,
        message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    } finally {
      if (!silent) {
        isLoadingNotifier.value = false;
      }
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// Menandai seluruh notifikasi penolakan aktif sebagai sudah dibaca.
  Future<bool> markAllAsRead() async {
    if (!_isKaderAuthenticated) return false;

    final client = _overrideClient ?? http.Client();
    final shouldCloseClient = _overrideClient == null;

    try {
      final res = await client
          .post(
            Uri.parse(ApiConfig.kaderNotifikasiRead),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        unreadCountNotifier.value = 0;
        notificationsNotifier.value = List.unmodifiable(
          notificationsNotifier.value
              .map((item) => item.copyWith(isUnread: false)),
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// Menghapus satu notifikasi penolakan berdasarkan ID.
  Future<KaderNotifikasiActionResult> deleteNotification(
    String notificationId,
  ) async {
    if (!_isKaderAuthenticated) {
      return const KaderNotifikasiActionResult(
        success: false,
        message: 'Sesi login tidak valid. Silakan masuk kembali.',
        statusCode: 401,
      );
    }

    final client = _overrideClient ?? http.Client();
    final shouldCloseClient = _overrideClient == null;

    try {
      final res = await client
          .delete(
            Uri.parse(ApiConfig.kaderNotifikasiById(notificationId)),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = _tryDecodeMap(res.body);
      final message = decoded['message']?.toString().trim();

      if (res.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : const <String, dynamic>{};

        final updatedList = notificationsNotifier.value
            .where((item) => item.id != notificationId)
            .toList();
        final unread = (data['unread_count'] as num?)?.toInt() ??
            updatedList.where((n) => n.isUnread).length;
        final remaining =
            (data['remaining_count'] as num?)?.toInt() ?? updatedList.length;

        notificationsNotifier.value = List.unmodifiable(updatedList);
        unreadCountNotifier.value = unread;

        return KaderNotifikasiActionResult(
          success: true,
          message: (message != null && message.isNotEmpty)
              ? message
              : 'Notifikasi penolakan berhasil dihapus.',
          statusCode: res.statusCode,
          remainingCount: remaining,
          unreadCount: unread,
        );
      }

      return KaderNotifikasiActionResult(
        success: false,
        message: (message != null && message.isNotEmpty)
            ? message
            : 'Gagal menghapus notifikasi. Silakan coba lagi.',
        statusCode: res.statusCode,
      );
    } catch (_) {
      return const KaderNotifikasiActionResult(
        success: false,
        message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// Menghapus seluruh notifikasi penolakan sekaligus.
  Future<KaderNotifikasiActionResult> deleteAllNotifications() async {
    if (!_isKaderAuthenticated) {
      return const KaderNotifikasiActionResult(
        success: false,
        message: 'Sesi login tidak valid. Silakan masuk kembali.',
        statusCode: 401,
      );
    }

    final client = _overrideClient ?? http.Client();
    final shouldCloseClient = _overrideClient == null;

    try {
      final res = await client
          .delete(
            Uri.parse(ApiConfig.kaderNotifikasi),
            headers: ApiConfig.headers(token: AuthService.currentToken),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = _tryDecodeMap(res.body);
      final message = decoded['message']?.toString().trim();

      if (res.statusCode == 200 && decoded['success'] == true) {
        notificationsNotifier.value = const [];
        unreadCountNotifier.value = 0;

        return KaderNotifikasiActionResult(
          success: true,
          message: (message != null && message.isNotEmpty)
              ? message
              : 'Semua notifikasi penolakan berhasil dihapus.',
          statusCode: res.statusCode,
          remainingCount: 0,
          unreadCount: 0,
        );
      }

      return KaderNotifikasiActionResult(
        success: false,
        message: (message != null && message.isNotEmpty)
            ? message
            : 'Gagal menghapus semua notifikasi. Silakan coba lagi.',
        statusCode: res.statusCode,
      );
    } catch (_) {
      return const KaderNotifikasiActionResult(
        success: false,
        message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// Bersihkan seluruh state notifikasi saat user logout.
  void clear() {
    notificationsNotifier.value = const [];
    unreadCountNotifier.value = 0;
    isLoadingNotifier.value = false;
    _lastFetchedAt = null;
  }

  Map<String, dynamic> _tryDecodeMap(String body) {
    try {
      final raw = jsonDecode(body);
      if (raw is Map<String, dynamic>) {
        return raw;
      }
    } catch (_) {}
    return const {};
  }
}
