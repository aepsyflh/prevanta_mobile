import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

class MonitoringSummary {
  final int total;
  final int normal;
  final int pendek;
  final int sangatPendek;

  const MonitoringSummary({
    required this.total,
    required this.normal,
    required this.pendek,
    required this.sangatPendek,
  });

  factory MonitoringSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0);
    }
    return MonitoringSummary(
      total: _asInt(json['total']),
      normal: _asInt(json['normal']),
      pendek: _asInt(json['pendek']),
      sangatPendek: _asInt(json['sangat_pendek']),
    );
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}

class MonitoringResult {
  final bool success;
  final String message;
  final MonitoringSummary summary;
  final List<BalitaMonitoringItem> balita;

  const MonitoringResult({
    required this.success,
    required this.message,
    required this.summary,
    required this.balita,
  });
}

class MonitoringService {
  /// Mengambil daftar balita untuk monitoring
  Future<MonitoringResult> getMonitoringBalita({String? search, String? role}) async {
    final effectiveRole = (role ?? AuthService.currentUser?.role ?? 'kader').toLowerCase();
    String endpoint = effectiveRole == 'bidan'
        ? ApiConfig.bidanMonitoringBalita
        : ApiConfig.monitoringBalita;

    if (search != null && search.trim().isNotEmpty) {
      endpoint += '?search=${Uri.encodeComponent(search.trim())}';
    }

    final url = Uri.parse(endpoint);

    try {
      final response = await http.get(
        url,
        headers: ApiConfig.headers(token: AuthService.currentToken),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['success'] == true && body['data'] != null) {
          final data = body['data'] as Map<String, dynamic>;
          final summary = MonitoringSummary.fromJson(data['summary'] as Map<String, dynamic>?);
          final rawBalita = data['balita'] as List<dynamic>? ?? [];

          final List<BalitaMonitoringItem> items = rawBalita.map((item) {
            final json = item as Map<String, dynamic>;
            return _mapToBalitaMonitoringItem(json);
          }).toList();

          return MonitoringResult(
            success: true,
            message: 'Data berhasil dimuat',
            summary: summary,
            balita: items,
          );
        }
      }

      // Jika gagal dari server, coba fallback ke data lokal Bidan jika role bidan
      if (effectiveRole == 'bidan') {
        final fallbackItems = BidanService().getMonitoringItems();
        return _buildFallbackResult(fallbackItems);
      }

      return const MonitoringResult(
        success: false,
        message: 'Gagal memuat data balita',
        summary: MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0),
        balita: [],
      );
    } catch (e) {
      // Offline fallback
      if (effectiveRole == 'bidan') {
        final fallbackItems = BidanService().getMonitoringItems();
        return _buildFallbackResult(fallbackItems);
      }

      return MonitoringResult(
        success: false,
        message: 'Terjadi kesalahan koneksi ($e)',
        summary: const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0),
        balita: [],
      );
    }
  }

  static MonitoringResult _buildFallbackResult(List<BalitaMonitoringItem> items) {
    int normal = 0;
    int pendek = 0;
    int sangatPendek = 0;
    for (final it in items) {
      if (it.statusKey == 'normal') {
        normal++;
      } else if (it.statusKey == 'warning') {
        pendek++;
      } else if (it.statusKey == 'danger') {
        sangatPendek++;
      }
    }
    return MonitoringResult(
      success: true,
      message: 'Data lokal offline berhasil dimuat',
      summary: MonitoringSummary(
        total: items.length,
        normal: normal,
        pendek: pendek,
        sangatPendek: sangatPendek,
      ),
      balita: items,
    );
  }

  /// Menghapus data balita
  Future<bool> deleteBalita(String id) async {
    final url = Uri.parse('${ApiConfig.balita}/$id');

    try {
      final response = await http.delete(
        url,
        headers: ApiConfig.headers(token: AuthService.currentToken),
      );

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static BalitaMonitoringItem _mapToBalitaMonitoringItem(Map<String, dynamic> json) {
    final String rawNama = (json['nama'] ?? '').toString();
    final String initial = rawNama.isNotEmpty ? rawNama.trim()[0].toUpperCase() : 'B';
    final String tglLahirRaw = (json['tanggal_lahir'] ?? '').toString();

    // Hitung Usia
    String usiaStr = '-';
    if (tglLahirRaw.isNotEmpty) {
      try {
        final birthDate = DateTime.parse(tglLahirRaw);
        final now = DateTime.now();
        int months = (now.year - birthDate.year) * 12 + now.month - birthDate.month;
        if (now.day < birthDate.day) months--;
        if (months < 0) months = 0;
        usiaStr = '$months Bulan';
      } catch (_) {
        usiaStr = '-';
      }
    }

    // Format Tanggal
    String formatTgl(String? raw) {
      if (raw == null || raw.isEmpty) return '-';
      try {
        final date = DateTime.parse(raw);
        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
        return '${date.day} ${months[date.month - 1]} ${date.year}';
      } catch (_) {
        return raw;
      }
    }

    final String tglLahirFormatted = formatTgl(tglLahirRaw);

    // Pengukuran Terakhir
    final peng = json['latest_pengukuran'] as Map<String, dynamic>?;
    final String tglUkurFormatted = peng != null ? formatTgl(peng['tanggal_pengukuran']?.toString()) : '-';
    final double pbTb = peng != null ? (double.tryParse(peng['tinggi_badan']?.toString() ?? '') ?? 0.0) : 0.0;
    final double bb = peng != null ? (double.tryParse(peng['berat_badan']?.toString() ?? '') ?? 0.0) : 0.0;
    final double lila = peng != null ? (double.tryParse(peng['lingkar_lengan_atas']?.toString() ?? '') ?? 0.0) : 0.0;

    // Status & Label
    String statusKey = (json['status_key'] ?? '').toString().toLowerCase();
    if (statusKey == 'success') statusKey = 'normal';
    if (!['danger', 'warning', 'info', 'normal'].contains(statusKey)) {
      statusKey = 'info';
    }

    Color avatarColor = AppColors.primary;
    String? referral;
    if (statusKey == 'danger') {
      avatarColor = AppColors.red;
      referral = 'Perlu rujukan';
    } else if (statusKey == 'warning') {
      avatarColor = AppColors.amber;
      referral = 'Perlu Pemantauan';
    } else if (statusKey == 'normal') {
      avatarColor = AppColors.green;
    }

    // Orang Tua / Ibu
    final ot = json['orang_tua'] as Map<String, dynamic>?;
    final String namaIbu = ot != null && ot['nama'] != null && ot['nama'].toString().isNotEmpty
        ? 'Ny. ${ot['nama']}'
        : (json['alamat']?.toString() ?? 'Orang Tua');

    final String highlight = (json['highlight_label'] ?? 'Pemantauan Rutin').toString();

    return BalitaMonitoringItem(
      id: (json['id'] ?? '').toString(),
      nama: rawNama,
      nik: (json['nik'] ?? '').toString(),
      usia: usiaStr,
      tanggalLahir: tglLahirFormatted,
      ibu: namaIbu,
      tanggalUkur: tglUkurFormatted,
      pbTb: pbTb,
      bb: bb,
      lila: lila,
      statusKey: statusKey,
      highlightLabel: highlight,
      referralLabel: referral,
      initial: initial,
      avatarColor: avatarColor,
      jenisKelamin: (json['jenis_kelamin'] ?? 'L').toString(),
    );
  }
}

