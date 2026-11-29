import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';

class JadwalItemModel {
  final String id;
  final String namaKegiatan;
  final String tanggalRaw; // '2025-05-15'
  final String tanggalFormatted; // 'Rabu, 15 Mei 2025'
  final String waktuMulai; // '08:00'
  final String waktuSelesai; // '11:30'
  final String waktuLabel; // '08.00 - 11.30 WIB'
  final String lokasi;
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final String? keterangan;

  const JadwalItemModel({
    required this.id,
    required this.namaKegiatan,
    required this.tanggalRaw,
    required this.tanggalFormatted,
    this.waktuMulai = '08:00',
    this.waktuSelesai = '11:30',
    this.waktuLabel = '08.00 - 11.30 WIB',
    required this.lokasi,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    this.keterangan,
  });

  factory JadwalItemModel.fromJson(Map<String, dynamic> json, {String defaultStatus = 'Mendatang'}) {
    final rawDate = json['tanggal']?.toString() ?? '';
    final formattedDate = _formatTanggal(rawDate);

    String status = defaultStatus;
    Color statusColor = AppColors.primaryDark;
    Color statusBgColor = AppColors.primaryLight;

    if (rawDate.isNotEmpty) {
      try {
        final parsed = DateTime.parse(rawDate);
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final dateOnly = DateTime(parsed.year, parsed.month, parsed.day);

        if (dateOnly.isAtSameMomentAs(today)) {
          status = 'Hari Ini';
          statusColor = AppColors.primaryDark;
          statusBgColor = AppColors.primaryLight;
        } else if (dateOnly.isBefore(today)) {
          status = 'Selesai';
          statusColor = AppColors.greenDark;
          statusBgColor = AppColors.greenTint;
        } else {
          status = 'Mendatang';
          statusColor = AppColors.primaryDark;
          statusBgColor = AppColors.primaryLight;
        }
      } catch (_) {}
    }

    return JadwalItemModel(
      id: json['id']?.toString() ?? '',
      namaKegiatan: json['jenis_kegiatan']?.toString() ?? '-',
      tanggalRaw: rawDate,
      tanggalFormatted: formattedDate,
      waktuMulai: json['waktu_mulai']?.toString() ?? '08:00',
      waktuSelesai: json['waktu_selesai']?.toString() ?? '11:30',
      waktuLabel: json['waktu_label']?.toString() ?? '08.00 - 11.30 WIB',
      lokasi: json['lokasi']?.toString() ?? 'Posyandu',
      status: status,
      statusColor: statusColor,
      statusBgColor: statusBgColor,
      keterangan: json['keterangan']?.toString(),
    );
  }

  static String _formatTanggal(String raw) {
    if (raw.isEmpty) return '-';
    try {
      final d = DateTime.parse(raw);
      const months = [
        '',
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember'
      ];
      const days = ['', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
      return '${days[d.weekday]}, ${d.day} ${months[d.month]} ${d.year}';
    } catch (_) {
      return raw;
    }
  }

  static String _extractDay(String raw) {
    if (raw.isEmpty) return '-';
    try {
      return DateTime.parse(raw).day.toString();
    } catch (_) {
      return '-';
    }
  }

  static String _extractMonthAbbr(String raw) {
    if (raw.isEmpty) return '-';
    try {
      const abbr = ['', 'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN', 'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES'];
      return abbr[DateTime.parse(raw).month];
    } catch (_) {
      return '-';
    }
  }
}

class JadwalStatistik {
  final int totalBulanIni;
  final int sudahLewat;

  const JadwalStatistik({
    this.totalBulanIni = 0,
    this.sudahLewat = 0,
  });

  factory JadwalStatistik.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const JadwalStatistik();
    return JadwalStatistik(
      totalBulanIni: json['total_bulan_ini'] is int
          ? json['total_bulan_ini']
          : int.tryParse(json['total_bulan_ini']?.toString() ?? '0') ?? 0,
      sudahLewat: json['sudah_lewat'] is int
          ? json['sudah_lewat']
          : int.tryParse(json['sudah_lewat']?.toString() ?? '0') ?? 0,
    );
  }
}

class JadwalResult {
  final bool success;
  final String message;
  final JadwalStatistik statistik;
  final List<JadwalItemModel> semuaJadwal;
  final List<JadwalItemModel> jadwalHariIni;
  final List<JadwalItemModel> jadwalMendatang;
  final List<JadwalItemModel> jadwalLewat;

  const JadwalResult({
    required this.success,
    required this.message,
    required this.statistik,
    required this.semuaJadwal,
    required this.jadwalHariIni,
    required this.jadwalMendatang,
    required this.jadwalLewat,
  });

  factory JadwalResult.empty({String message = ''}) {
    return JadwalResult(
      success: false,
      message: message,
      statistik: const JadwalStatistik(),
      semuaJadwal: const [],
      jadwalHariIni: const [],
      jadwalMendatang: const [],
      jadwalLewat: const [],
    );
  }
}

class JadwalService {
  /// Mengambil semua jadwal kegiatan dari API
  Future<JadwalResult> getJadwal() async {
    try {
      final token = AuthService.currentToken;
      final response = await http.get(
        Uri.parse(ApiConfig.jadwal),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final data = body['data'] as Map<String, dynamic>? ?? {};

        final stats = JadwalStatistik.fromJson(data['statistik'] as Map<String, dynamic>?);

        final List<dynamic> listHariIni = data['jadwal_hari_ini'] ?? [];
        final List<dynamic> listMendatang = data['jadwal_mendatang'] ?? [];
        final List<dynamic> listLewat = data['jadwal_lewat'] ?? [];

        final hariIni = listHariIni
            .map((e) => JadwalItemModel.fromJson(e as Map<String, dynamic>, defaultStatus: 'Hari Ini'))
            .toList();

        final mendatang = listMendatang
            .map((e) => JadwalItemModel.fromJson(e as Map<String, dynamic>, defaultStatus: 'Mendatang'))
            .toList();

        final lewat = listLewat
            .map((e) => JadwalItemModel.fromJson(e as Map<String, dynamic>, defaultStatus: 'Selesai'))
            .toList();

        // Gabungkan jadwal mendatang & hari ini sebagai prioritas tampilan agenda
        final semua = [...hariIni, ...mendatang];

        return JadwalResult(
          success: true,
          message: 'Berhasil memuat jadwal',
          statistik: stats,
          semuaJadwal: semua.isNotEmpty ? semua : lewat,
          jadwalHariIni: hariIni,
          jadwalMendatang: mendatang,
          jadwalLewat: lewat,
        );
      } else {
        return JadwalResult.empty(message: 'Gagal memuat jadwal (${response.statusCode})');
      }
    } catch (e) {
      return JadwalResult.empty(message: 'Terjadi kesalahan koneksi: $e');
    }
  }

  /// Menambahkan jadwal kegiatan baru
  Future<({bool success, String message})> createJadwal({
    required String jenisKegiatan,
    required String tanggal, // Format YYYY-MM-DD
    String? waktuMulai, // Format HH:mm
    String? waktuSelesai, // Format HH:mm
    String? lokasi,
    String? keterangan,
  }) async {
    try {
      final token = AuthService.currentToken;
      final response = await http.post(
        Uri.parse(ApiConfig.jadwal),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'jenis_kegiatan': jenisKegiatan,
          'tanggal': tanggal,
          if (waktuMulai != null && waktuMulai.isNotEmpty) 'waktu_mulai': waktuMulai,
          if (waktuSelesai != null && waktuSelesai.isNotEmpty) 'waktu_selesai': waktuSelesai,
          if (lokasi != null && lokasi.isNotEmpty) 'lokasi': lokasi,
          if (keterangan != null && keterangan.isNotEmpty) 'keterangan': keterangan,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return (
          success: true,
          message: body['message']?.toString() ?? 'Jadwal berhasil ditambahkan.',
        );
      } else if (response.statusCode == 422) {
        final errors = body['errors'] as Map<String, dynamic>?;
        final firstError = errors?.values.first is List
            ? (errors!.values.first as List).first.toString()
            : body['message']?.toString() ?? 'Validasi gagal';
        return (success: false, message: firstError);
      } else {
        return (
          success: false,
          message: body['message']?.toString() ?? 'Gagal menyimpan jadwal.',
        );
      }
    } catch (e) {
      return (success: false, message: 'Gagal terhubung ke server');
    }
  }

  /// Menghapus jadwal kegiatan
  Future<({bool success, String message})> deleteJadwal(String id) async {
    try {
      final token = AuthService.currentToken;
      final response = await http.delete(
        Uri.parse('${ApiConfig.jadwal}/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return (
          success: true,
          message: body['message']?.toString() ?? 'Jadwal berhasil dihapus.',
        );
      } else {
        return (
          success: false,
          message: body['message']?.toString() ?? 'Gagal menghapus jadwal.',
        );
      }
    } catch (e) {
      return (success: false, message: 'Gagal terhubung ke server');
    }
  }
}

