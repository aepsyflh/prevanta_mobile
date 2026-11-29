// File: lib/features/orang_tua/service/notifikasi_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/config/notification_config.dart';
import 'package:prevanta_mobile/core/service/local_reminder_service.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';

/// Model jadwal posyandu dari API Laravel
class JadwalNotifModel {
  final int id;
  final String jenisKegiatan;
  final String tanggal; // 'Y-m-d' dari Laravel
  final String waktuMulai; // 'HH:mm'
  final String? waktuSelesai; // 'HH:mm'
  final String waktuJamLabel; // '08.00 - 11.30 WIB'
  final String? lokasi;
  final String? keterangan;
  final String tanggalLabel; // "Senin, 25 November 2026"
  final String waktuLabel; // relatif: "Besok", "3 hari lagi", "Hari Ini"
  final bool isHariIni;
  final bool isMendatang;

  const JadwalNotifModel({
    required this.id,
    required this.jenisKegiatan,
    required this.tanggal,
    this.waktuMulai = '08:00',
    this.waktuSelesai = '11:30',
    this.waktuJamLabel = '08.00 - 11.30 WIB',
    this.lokasi,
    this.keterangan,
    required this.tanggalLabel,
    required this.waktuLabel,
    required this.isHariIni,
    required this.isMendatang,
  });

  ReminderScheduleItem toReminderScheduleItem() => ReminderScheduleItem(
        id: id,
        jenisKegiatan: jenisKegiatan,
        tanggal: tanggal,
        waktuMulai: waktuMulai,
        waktuSelesai: waktuSelesai,
        waktuLabel: waktuJamLabel,
        lokasi: lokasi,
        keterangan: keterangan,
      );

  factory JadwalNotifModel.fromJson(Map<String, dynamic> json) {
    final String tglRaw = (json['tanggal'] ?? '').toString();
    DateTime? tglDate;
    try {
      if (tglRaw.isNotEmpty) tglDate = DateTime.parse(tglRaw);
    } catch (_) {}

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tglDay = tglDate != null
        ? DateTime(tglDate.year, tglDate.month, tglDate.day)
        : null;

    final diff = tglDay != null ? tglDay.difference(today).inDays : 0;

    final bool isHariIni = diff == 0;
    final bool isMendatang = diff > 0;

    String waktuLabel;
    if (diff < 0) {
      waktuLabel = '${diff.abs()} hari yang lalu';
    } else if (diff == 0) {
      waktuLabel = 'Hari Ini';
    } else if (diff == 1) {
      waktuLabel = 'Besok';
    } else {
      waktuLabel = '$diff hari lagi';
    }

    String tanggalLabel = tglRaw;
    if (tglDate != null) {
      tanggalLabel = NotificationConfig.formatTanggalIndonesia(tglDate);
    }

    final mulaiRaw = (json['waktu_mulai'] ?? '08:00').toString().trim();
    final selesaiRaw = json['waktu_selesai']?.toString().trim();
    final jamLabelRaw = json['waktu_label']?.toString().trim();

    return JadwalNotifModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      jenisKegiatan: (json['jenis_kegiatan'] ?? 'Kegiatan Posyandu').toString(),
      tanggal: tglRaw,
      waktuMulai: mulaiRaw.length >= 5 ? mulaiRaw.substring(0, 5) : '08:00',
      waktuSelesai: (selesaiRaw != null && selesaiRaw.length >= 5)
          ? selesaiRaw.substring(0, 5)
          : null,
      waktuJamLabel: (jamLabelRaw != null && jamLabelRaw.isNotEmpty)
          ? jamLabelRaw
          : '08.00 - 11.30 WIB',
      lokasi: json['lokasi']?.toString(),
      keterangan: json['keterangan']?.toString(),
      tanggalLabel: tanggalLabel,
      waktuLabel: waktuLabel,
      isHariIni: isHariIni,
      isMendatang: isMendatang,
    );
  }
}

class NotifikasiResponse {
  final List<JadwalNotifModel> hariIni;
  final List<JadwalNotifModel> mendatang;
  final List<JadwalNotifModel> lewat;

  const NotifikasiResponse({
    required this.hariIni,
    required this.mendatang,
    required this.lewat,
  });

  List<JadwalNotifModel> get semua => [...hariIni, ...mendatang, ...lewat];
}

class NotifikasiService {
  Future<NotifikasiResponse?> getJadwalNotifikasi() async {
    final String urlString = ApiConfig.ortuJadwal;
    final Uri url = Uri.parse(urlString);

    String? token = AuthService.currentToken;
    if (token == null || token.isEmpty) {
      await AuthService().restoreSession();
      token = AuthService.currentToken;
    }

    try {
      final response = await http
          .get(url, headers: ApiConfig.headers(token: token))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? {};

        List<JadwalNotifModel> parseList(String key) {
          final raw = data[key];
          if (raw is List) {
            return raw
                .whereType<Map<String, dynamic>>()
                .map(JadwalNotifModel.fromJson)
                .toList();
          }
          return [];
        }

        final result = NotifikasiResponse(
          hariIni: parseList('jadwal_hari_ini'),
          mendatang: parseList('jadwal_mendatang'),
          lewat: parseList('jadwal_lewat'),
        );

        // Diff & Reconcile pengingat lokal setiap kali jadwal terbaru dimuat
        final activeById = <int, ReminderScheduleItem>{};
        for (final item in [...result.hariIni, ...result.mendatang]) {
          if (item.id > 0) activeById[item.id] = item.toReminderScheduleItem();
        }
        unawaited(
          LocalReminderService.instance.syncWithActiveSchedules(
            activeById.values.toList(),
            targetRoute: AppRoutes.ortuNotifikasi,
          ),
        );

        return result;
      } else {
        debugPrint(
          'Gagal fetch jadwal notifikasi (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error fetch jadwal notifikasi: $e');
    }

    return null;
  }
}
