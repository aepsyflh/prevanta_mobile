import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/bidan/models/balita_verifikasi.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

class BidanActionResult {
  final bool success;
  final String message;
  final int? statusCode;

  const BidanActionResult({
    required this.success,
    required this.message,
    this.statusCode,
  });
}

class BidanService {
  static final BidanService _instance = BidanService._internal();
  factory BidanService() => _instance;
  BidanService._internal();

  /// State data balita verifikasi (diisi dari backend melalui syncWithBackend)
  final List<BalitaVerifikasi> _balitaList = [];

  List<BalitaVerifikasi> get allBalita => List.unmodifiable(_balitaList);

  @visibleForTesting
  void setBalitaListForTesting(List<BalitaVerifikasi> items) {
    _balitaList
      ..clear()
      ..addAll(items);
  }

  /// Mengambil data monitoring balita (format BalitaMonitoringItem)
  List<BalitaMonitoringItem> getMonitoringItems() {
    return _balitaList.map((b) {
      String usiaStr;
      if (b.umurBulan >= 12) {
        final tahun = b.umurBulan ~/ 12;
        final sisaBulan = b.umurBulan % 12;
        usiaStr = sisaBulan == 0 ? '$tahun Tahun' : '$tahun Thn $sisaBulan Bln';
      } else {
        usiaStr = '${b.umurBulan} Bulan';
      }

      String tglLahirStr = '-';
      switch (b.id) {
        case '1':
          tglLahirStr = '09 Sep 2026';
          break;
        case '2':
          tglLahirStr = '24 Sep 2026';
          break;
        case '3':
          tglLahirStr = '06 Agu 2026';
          break;
        case '4':
          tglLahirStr = '11 Jun 2026';
          break;
        case '5':
          tglLahirStr = '01 Feb 2022';
          break;
        case '6':
          tglLahirStr = '12 Apr 2026';
          break;
      }

      String statusKey;
      String highlightLabel;
      String? referralLabel;
      Color avatarColor;

      switch (b.status) {
        case StatusGizi.sangatPendek:
          statusKey = 'danger';
          highlightLabel = 'Sangat Pendek (${b.zScoreLabel})';
          referralLabel = 'Rujukan Puskesmas & PMT';
          avatarColor = AppColors.red;
          break;
        case StatusGizi.pendek:
          statusKey = 'warning';
          highlightLabel = 'Pendek (${b.zScoreLabel})';
          referralLabel = 'Perlu Pemantauan & PMT';
          avatarColor = AppColors.amber;
          break;
        case StatusGizi.normal:
          statusKey = 'normal';
          highlightLabel = 'Normal (${b.zScoreLabel})';
          referralLabel = b.sudahSah ? 'Terverifikasi' : 'Pemantauan Rutin';
          avatarColor = AppColors.green;
          break;
      }

      final ibuStr = b.alamat != null && b.alamat!.isNotEmpty
          ? '${b.namaIbu} · ${b.alamat}'
          : b.namaIbu;

      return BalitaMonitoringItem(
        id: b.id,
        nama: b.nama,
        nik: b.nik,
        usia: usiaStr,
        tanggalLahir: tglLahirStr,
        ibu: ibuStr,
        tanggalUkur: b.tanggalUkur,
        pbTb: b.pbTb,
        bb: b.bb,
        lila: b.lila,
        statusKey: statusKey,
        highlightLabel: highlightLabel,
        referralLabel: referralLabel,
        initial: b.nama.isNotEmpty ? b.nama[0].toUpperCase() : 'B',
        avatarColor: avatarColor,
        jenisKelamin: b.jenisKelamin == JenisKelamin.lakiLaki ? 'L' : 'P',
      );
    }).toList();
  }

  /// Verifikasi data pengukuran balita oleh Bidan (berdasarkan pengukuranId atau balitaId)
  Future<bool> verifikasiBalita({
    required String balitaId,
    int? pengukuranId,
    required StatusGizi status,
    required String catatan,
    required Set<String> tindakLanjut,
  }) async {
    // Cari index berdasarkan pengukuranId jika tersedia, atau balitaId
    int index = -1;
    if (pengukuranId != null) {
      index = _balitaList.indexWhere((x) => x.pengukuranId == pengukuranId);
    }
    if (index == -1) {
      index = _balitaList.indexWhere((x) => x.id == balitaId);
    }
    if (index == -1) return false;

    final target = _balitaList[index];
    final tindakLanjutStr = tindakLanjut.contains('rujukan') ? 'perlu' : 'tidak_perlu';
    final targetPengukuranId = target.pengukuranId ?? pengukuranId;

    // Kirim ke backend Laravel jika online dan pastikan berhasil sebelum update state lokal
    if (AuthService.currentToken != null && targetPengukuranId != null) {
      try {
        final url = Uri.parse(ApiConfig.bidanVerifikasiById(targetPengukuranId));
        final res = await http.post(
          url,
          headers: ApiConfig.headers(token: AuthService.currentToken),
          body: jsonEncode({
            'status': 'terverifikasi',
            'tindak_lanjut': tindakLanjutStr,
            'catatan_penyuluhan': catatan,
          }),
        );
        if (res.statusCode != 200 && res.statusCode != 201) {
          return false;
        }
      } catch (_) {
        return false;
      }
    }

    _balitaList[index] = target.copyWith(
      status: status,
      sudahSah: true,
      catatanPenyuluhan: catatan,
      tindakLanjut: tindakLanjutStr,
    );

    return true;
  }

  /// Menolak dan menghapus pengukuran balita yang belum terverifikasi oleh Bidan.
  Future<BidanActionResult> tolakPengukuran({
    required int pengukuranId,
    http.Client? httpClient,
  }) async {
    final token = AuthService.currentToken;
    if (token == null || token.isEmpty) {
      return const BidanActionResult(
        success: false,
        message: 'Sesi login tidak ditemukan. Silakan masuk kembali.',
        statusCode: 401,
      );
    }

    final client = httpClient ?? http.Client();
    final shouldCloseClient = httpClient == null;

    try {
      final url = Uri.parse(ApiConfig.bidanVerifikasiById(pengukuranId));
      final res = await client
          .delete(
            url,
            headers: ApiConfig.headers(token: token),
          )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic> decoded = {};
      try {
        final raw = jsonDecode(res.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {}

      final message = decoded['message']?.toString().trim();

      if (res.statusCode == 200 || res.statusCode == 204) {
        _balitaList.removeWhere((x) => x.pengukuranId == pengukuranId);
        return BidanActionResult(
          success: true,
          message: (message != null && message.isNotEmpty)
              ? message
              : 'Pengukuran ditolak dan dihapus. Kader dapat melakukan pengukuran ulang.',
          statusCode: res.statusCode,
        );
      }

      return BidanActionResult(
        success: false,
        message: (message != null && message.isNotEmpty)
            ? message
            : 'Gagal menolak pengukuran. Silakan coba lagi.',
        statusCode: res.statusCode,
      );
    } catch (_) {
      return const BidanActionResult(
        success: false,
        message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// Ringkasan statistik untuk Dasbor Bidan
  Map<String, dynamic> getSummaryMetrics() {
    final total = _balitaList.length;
    final normal = _balitaList.where((b) => b.status == StatusGizi.normal).length;
    final pendek = _balitaList.where((b) => b.status == StatusGizi.pendek).length;
    final sangatPendek = _balitaList.where((b) => b.status == StatusGizi.sangatPendek).length;
    final menunggu = _balitaList.where((b) => !b.sudahSah).length;
    final terverifikasi = _balitaList.where((b) => b.sudahSah).length;

    final stuntingCount = pendek + sangatPendek;
    final prevalensi = total > 0 ? ((stuntingCount / total) * 100).toStringAsFixed(1) : '0.0';

    return {
      'totalBalita': total,
      'giziNormal': normal,
      'pendek': pendek,
      'sangatPendek': sangatPendek,
      'stuntingCount': stuntingCount,
      'prevalensi': prevalensi,
      'menungguVerifikasi': menunggu,
      'terverifikasi': terverifikasi,
    };
  }

  /// Coba sinkronisasi data dari backend API Laravel
  Future<void> syncWithBackend() async {
    if (AuthService.currentToken == null) return;

    try {
      final url = Uri.parse(ApiConfig.bidanVerifikasi);
      final res = await http.get(
        url,
        headers: ApiConfig.headers(token: AuthService.currentToken),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['data'] is List) {
          final List list = data['data'];
          _balitaList.clear();
          for (final item in list) {
            _balitaList.add(BalitaVerifikasi.fromJson(item));
          }
        }
      }
    } catch (_) {
      // Offline fallback: tetap gunakan data riil SQL
    }
  }
}
