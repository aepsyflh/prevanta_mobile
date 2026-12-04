import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────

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

/// Metadata pagination dari server
class MonitoringMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  const MonitoringMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from = 0,
    this.to = 0,
  });

  bool get hasNextPage => currentPage < lastPage;

  factory MonitoringMeta.fromJson(
    Map<String, dynamic>? json, {
    int itemCount = 0,
  }) {
    if (json == null) {
      return MonitoringMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: 10,
        total: itemCount,
        from: itemCount > 0 ? 1 : 0,
        to: itemCount,
      );
    }
    final currentPage = MonitoringSummary._asInt(json['current_page']).clamp(1, 999999);
    final lastPage = MonitoringSummary._asInt(json['last_page']).clamp(1, 999999);
    final perPage = MonitoringSummary._asInt(json['per_page']).clamp(1, 50);
    final total = MonitoringSummary._asInt(json['total']);
    final hasFrom = json.containsKey('from') && json['from'] != null;
    final hasTo = json.containsKey('to') && json['to'] != null;
    final computedFrom = itemCount > 0 ? ((currentPage - 1) * perPage) + 1 : 0;
    final computedTo = itemCount > 0 ? computedFrom + itemCount - 1 : 0;

    return MonitoringMeta(
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
      from: hasFrom ? MonitoringSummary._asInt(json['from']) : computedFrom,
      to: hasTo ? MonitoringSummary._asInt(json['to']) : computedTo,
    );
  }
}

/// Hasil satu page dari server (digunakan untuk infinite scroll)
class MonitoringPage {
  final bool success;
  final String message;
  final MonitoringSummary summary;
  final List<BalitaMonitoringItem> balita;
  final MonitoringMeta meta;

  const MonitoringPage({
    required this.success,
    required this.message,
    required this.summary,
    required this.balita,
    required this.meta,
  });
}

/// Legacy alias — masih dipakai jika ada tempat lain yang menggunakannya
typedef MonitoringResult = MonitoringPage;

// ─────────────────────────────────────────────
// SERVICE
// ─────────────────────────────────────────────

class MonitoringService {
  /// Mengambil satu halaman data balita dari server.
  ///
  /// [page]    — nomor halaman (mulai 1)
  /// [perPage] — jumlah per halaman (default 10, max 50 di server)
  /// [search]  — cari nama / NIK
  /// [gender]  — 'L' | 'P' | null (semua)
  /// [status]  — 'normal' | 'pendek' | 'sangat_pendek' | null (semua)
  /// [role]    — 'kader' | 'bidan'
  Future<MonitoringPage> getMonitoringBalita({
    int page = 1,
    int perPage = 10,
    String? search,
    String? gender,
    String? status,
    String? role,
  }) async {
    final effectiveRole =
        (role ?? AuthService.currentUser?.role ?? 'kader').toLowerCase();
    final baseEndpoint = effectiveRole == 'bidan'
        ? ApiConfig.bidanMonitoringBalita
        : ApiConfig.monitoringBalita;

    // Build query params
    final params = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (gender != null && gender.isNotEmpty) {
      params['gender'] = gender;
    }
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }

    final uri = Uri.parse(baseEndpoint).replace(queryParameters: params);

    try {
      final response = await http
          .get(uri, headers: ApiConfig.headers(token: AuthService.currentToken))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['success'] == true && body['data'] != null) {
          final data = body['data'] as Map<String, dynamic>;
          final summary = MonitoringSummary.fromJson(
              data['summary'] as Map<String, dynamic>?);
          final rawBalita = data['balita'] as List<dynamic>? ?? [];

          final items = rawBalita
              .map((item) => _mapToBalitaMonitoringItem(
                  item as Map<String, dynamic>))
              .toList();
          final meta = MonitoringMeta.fromJson(
            data['meta'] as Map<String, dynamic>?,
            itemCount: items.length,
          );

          return MonitoringPage(
            success: true,
            message: 'Data berhasil dimuat',
            summary: summary,
            balita: items,
            meta: meta,
          );
        }
      }

      // Fallback offline bidan
      if (effectiveRole == 'bidan') {
        return _buildFallbackResult(
          BidanService().getMonitoringItems(),
          page: page,
          perPage: perPage,
        );
      }

      return MonitoringPage(
        success: false,
        message: 'Gagal memuat data balita',
        summary: const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0),
        balita: const [],
        meta: MonitoringMeta(currentPage: page, lastPage: 1, perPage: perPage, total: 0),
      );
    } on TimeoutException {
      if (effectiveRole == 'bidan') {
        return _buildFallbackResult(
          BidanService().getMonitoringItems(),
          page: page,
          perPage: perPage,
        );
      }
      return MonitoringPage(
        success: false,
        message: 'Koneksi timeout. Periksa jaringan Anda.',
        summary: const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0),
        balita: const [],
        meta: MonitoringMeta(currentPage: page, lastPage: 1, perPage: perPage, total: 0),
      );
    } catch (e) {
      if (effectiveRole == 'bidan') {
        return _buildFallbackResult(
          BidanService().getMonitoringItems(),
          page: page,
          perPage: perPage,
        );
      }
      return MonitoringPage(
        success: false,
        message: 'Terjadi kesalahan koneksi ($e)',
        summary: const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0),
        balita: const [],
        meta: MonitoringMeta(currentPage: page, lastPage: 1, perPage: perPage, total: 0),
      );
    }
  }

  static MonitoringPage _buildFallbackResult(
    List<BalitaMonitoringItem> items, {
    int page = 1,
    int perPage = 10,
  }) {
    int normal = 0, pendek = 0, sangatPendek = 0;
    for (final it in items) {
      if (it.statusKey == 'normal') {
        normal++;
      } else if (it.statusKey == 'warning') {
        pendek++;
      } else if (it.statusKey == 'danger') {
        sangatPendek++;
      }
    }

    final safePerPage = perPage.clamp(1, 50);
    final total = items.length;
    final lastPage = total == 0 ? 1 : ((total + safePerPage - 1) ~/ safePerPage);
    final safePage = page.clamp(1, lastPage);
    final startIndex = (safePage - 1) * safePerPage;
    final pagedItems = items.skip(startIndex).take(safePerPage).toList();
    final from = pagedItems.isEmpty ? 0 : startIndex + 1;
    final to = pagedItems.isEmpty ? 0 : startIndex + pagedItems.length;

    return MonitoringPage(
      success: true,
      message: 'Data lokal offline berhasil dimuat',
      summary: MonitoringSummary(
        total: total,
        normal: normal,
        pendek: pendek,
        sangatPendek: sangatPendek,
      ),
      balita: pagedItems,
      meta: MonitoringMeta(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: total,
        from: from,
        to: to,
      ),
    );
  }

  // ── Hapus Balita ──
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

  // ── Mapper JSON → BalitaMonitoringItem ──
  static BalitaMonitoringItem _mapToBalitaMonitoringItem(
      Map<String, dynamic> json) {
    final String rawNama = (json['nama'] ?? '').toString();
    final String initial =
        (json['inisial'] != null && json['inisial'].toString().trim().isNotEmpty)
            ? json['inisial'].toString().trim()
            : (rawNama.isNotEmpty ? rawNama.trim()[0].toUpperCase() : 'B');
    final String tglLahirRaw = (json['tanggal_lahir'] ?? '').toString();

    // Hitung Usia
    String usiaStr = '-';
    if (tglLahirRaw.isNotEmpty) {
      try {
        final birthDate = DateTime.parse(tglLahirRaw);
        final now = DateTime.now();
        int months =
            (now.year - birthDate.year) * 12 + now.month - birthDate.month;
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
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
        ];
        return '${date.day} ${months[date.month - 1]} ${date.year}';
      } catch (_) {
        return raw;
      }
    }

    final String tglLahirFormatted = formatTgl(tglLahirRaw);

    // Pengukuran Terakhir
    final peng = json['latest_pengukuran'] as Map<String, dynamic>?;
    final String tglUkurFormatted =
        peng != null ? formatTgl(peng['tanggal_pengukuran']?.toString()) : '-';
    final double pbTb = peng != null
        ? (double.tryParse(peng['tinggi_badan']?.toString() ?? '') ?? 0.0)
        : 0.0;
    final double bb = peng != null
        ? (double.tryParse(peng['berat_badan']?.toString() ?? '') ?? 0.0)
        : 0.0;
    final double lila = peng != null
        ? (double.tryParse(peng['lingkar_lengan_atas']?.toString() ?? '') ?? 0.0)
        : 0.0;

    // Status & Label
    String statusKey = (json['status_key'] ?? '').toString().toLowerCase();
    if (statusKey == 'success') statusKey = 'normal';
    if (!['danger', 'warning', 'info', 'normal'].contains(statusKey)) {
      statusKey = 'info';
    }

    Color avatarColor = AppColors.primary;
    if (statusKey == 'danger') {
      avatarColor = AppColors.red;
    } else if (statusKey == 'warning') {
      avatarColor = AppColors.amber;
    } else if (statusKey == 'normal') {
      avatarColor = AppColors.green;
    }

    // Ambil status pertumbuhan dan z-score dari latest_pengukuran
    final String? statusPertumbuhan = peng?['status_pertumbuhan']?.toString();
    final String? zScore = peng?['z_score']?.toString();

    // Orang Tua
    final ot = json['orang_tua'] as Map<String, dynamic>?;
    final String namaIbu =
        ot != null && ot['nama'] != null && ot['nama'].toString().isNotEmpty
            ? 'Ny. ${ot['nama']}'
            : (json['alamat']?.toString() ?? 'Orang Tua');

    // Highlight Label persis seperti di web:
    // normal -> Sesuai KMS
    // pendek -> Perlu Pemantauan
    // sangat pendek -> Perlu Rujukan
    final String highlight = json['highlight_label']?.toString() ??
        (statusKey == 'danger'
            ? 'Perlu Rujukan'
            : statusKey == 'warning'
                ? 'Perlu Pemantauan'
                : statusKey == 'normal'
                    ? 'Sesuai KMS'
                    : 'Pemantauan Rutin');

    // Foto profil
    final rawUrl = json['foto_profil_url']?.toString().trim();
    final rawPath = json['foto_profil']?.toString().trim();
    final String? resolvedPhoto = ApiConfig.resolveStorageUrl(
      (rawUrl != null && rawUrl.isNotEmpty)
          ? rawUrl
          : (rawPath != null && rawPath.isNotEmpty)
              ? rawPath
              : null,
    );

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
      statusPertumbuhan: statusPertumbuhan,
      zScore: zScore,
      initial: initial,
      avatarColor: avatarColor,
      jenisKelamin: (json['jenis_kelamin'] ?? 'L').toString(),
      photoUrl: resolvedPhoto,
    );
  }
}
