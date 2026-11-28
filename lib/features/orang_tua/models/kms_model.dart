// File: lib/features/orang_tua/models/kms_model.dart
import 'package:prevanta_mobile/shared/models/kms_chart_point_model.dart';

// [TEMPEL BLOK 1A DI SINI: KmsMeasurementModel]
class KmsMeasurementModel {
  final int id;
  final String tanggal;
  final String usiaLabel;
  final bool isVerified;
  final String verifikasiLabel;
  final double tinggiBadan;
  final double beratBadan;
  final double lila;
  final double lingkarKepala;
  final double? zScore;
  final String statusPertumbuhan;
  final String tone; // 'danger' | 'warning' | 'ok'
  final String bbBadge;
  final String lilaBadge;
  final String lkBadge;
  final String tindakLanjut;
  final String? catatanPenyuluhan;
  final String konselor;
  final String pendamping;

  const KmsMeasurementModel({
    required this.id,
    required this.tanggal,
    required this.usiaLabel,
    required this.isVerified,
    required this.verifikasiLabel,
    required this.tinggiBadan,
    required this.beratBadan,
    required this.lila,
    required this.lingkarKepala,
    this.zScore,
    required this.statusPertumbuhan,
    required this.tone,
    required this.bbBadge,
    required this.lilaBadge,
    required this.lkBadge,
    required this.tindakLanjut,
    this.catatanPenyuluhan,
    required this.konselor,
    required this.pendamping,
  });

  /// Teks chip pada kotak Tinggi Badan, contoh: "-3.12 SD • Sangat Pendek"
  String get tbBadgeLabel {
    if (zScore == null) return statusPertumbuhan;
    final sign = zScore! > 0 ? '+' : '';
    return '$sign${zScore!.toStringAsFixed(2)} SD • $statusPertumbuhan';
  }

  /// Level warna untuk kotak LILA ('danger' | 'warning' | 'ok')
  String get lilaTone {
    final lower = lilaBadge.toLowerCase();
    if (lower.contains('merah') || (lila > 0 && lila < 11.5)) return 'danger';
    if (lower.contains('kuning') || (lila >= 11.5 && lila < 12.5)) {
      return 'warning';
    }
    return 'ok';
  }

  factory KmsMeasurementModel.fromJson(Map<String, dynamic> json) {
    final String status =
        (json['status_pertumbuhan'] ?? 'Normal').toString();
    final String statusLower = status.toLowerCase();

    String computedTone = (json['tone'] ?? '').toString();
    if (computedTone.isEmpty) {
      if (statusLower.contains('sangat pendek') ||
          statusLower.contains('buruk')) {
        computedTone = 'danger';
      } else if (statusLower.contains('pendek') ||
          statusLower.contains('kurang')) {
        computedTone = 'warning';
      } else {
        computedTone = 'ok';
      }
    }

    return KmsMeasurementModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      tanggal: (json['tanggal'] ?? '-').toString(),
      usiaLabel: (json['usia_label'] ?? '-').toString(),
      isVerified: json['is_verified'] == true,
      verifikasiLabel:
          (json['verifikasi_label'] ?? 'Terverifikasi oleh Bidan Desa')
              .toString(),
      tinggiBadan:
          double.tryParse('${json['tinggi_badan'] ?? 0}') ?? 0.0,
      beratBadan:
          double.tryParse('${json['berat_badan'] ?? 0}') ?? 0.0,
      lila: double.tryParse('${json['lila'] ?? 0}') ?? 0.0,
      lingkarKepala:
          double.tryParse('${json['lingkar_kepala'] ?? 0}') ?? 0.0,
      zScore: json['z_score'] != null
          ? double.tryParse('${json['z_score']}')
          : null,
      statusPertumbuhan: status,
      tone: computedTone,
      bbBadge: (json['bb_badge'] ?? 'BB Normal').toString(),
      lilaBadge: (json['lila_badge'] ?? 'Pita Hijau - Normal').toString(),
      lkBadge: (json['lk_badge'] ?? 'Normosefali - Sesuai').toString(),
      tindakLanjut: (json['tindak_lanjut'] ??
              'Pemantauan rutin sesuai jadwal Posyandu.')
          .toString(),
      catatanPenyuluhan: json['catatan_penyuluhan']?.toString(),
      konselor: (json['konselor'] ?? 'Bidan Desa').toString(),
      pendamping: (json['pendamping'] ?? 'Kader Posyandu').toString(),
    );
  }
}




// [TEMPEL BLOK 1B DI SINI: KmsImmunizationRecordModel]
class KmsImmunizationRecordModel {
  final int id;
  final String tipe; // 'Imunisasi' atau 'Vitamin'
  final String nama;
  final String deskripsi;
  final String tanggal;
  final String usiaLabel;
  final String status;
  final String petugas;

  const KmsImmunizationRecordModel({
    required this.id,
    required this.tipe,
    required this.nama,
    required this.deskripsi,
    required this.tanggal,
    required this.usiaLabel,
    required this.status,
    required this.petugas,
  });

  factory KmsImmunizationRecordModel.fromJson(Map<String, dynamic> json) {
    return KmsImmunizationRecordModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      tipe: (json['tipe'] ?? 'Imunisasi').toString(),
      nama: (json['nama'] ?? '-').toString(),
      deskripsi: (json['deskripsi'] ?? '-').toString(),
      tanggal: (json['tanggal'] ?? '-').toString(),
      usiaLabel: (json['usia_label'] ?? '-').toString(),
      status: (json['status'] ?? 'Tercatat').toString(),
      petugas: (json['petugas'] ?? 'Kader Posyandu').toString(),
    );
  }
}




// [TEMPEL BLOK 1D DI SINI: KmsPageModel]
class KmsPageModel {
  final int id;
  final String kodeBalita;
  final String nama;
  final String nik;
  final String jenisKelamin; // 'L' atau 'P'
  final String tanggalLahirLabel;
  final String usiaSekarangLabel;
  final String namaOrangTua;
  final String domisili;
  final String posyanduNama;
  final int notifCount;
  final String? fotoProfil;
  final KmsMeasurementModel? pengukuranTerakhir;
  final List<KmsMeasurementModel> riwayatPengukuran;
  final List<KmsImmunizationRecordModel> imunisasiVitaminList;
  final Map<String, List<KmsChartPointModel>> charts;

  const KmsPageModel({
    required this.id,
    required this.kodeBalita,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.tanggalLahirLabel,
    required this.usiaSekarangLabel,
    required this.namaOrangTua,
    required this.domisili,
    required this.posyanduNama,
    required this.notifCount,
    this.fotoProfil,
    this.pengukuranTerakhir,
    this.riwayatPengukuran = const [],
    required this.imunisasiVitaminList,
    required this.charts,
  });

  bool get isLakiLaki => jenisKelamin.toUpperCase() == 'L';

  /// Nama panggilan pendek anak untuk legenda grafik (contoh: "Pertumbuhan Revalino")
  String get namaPanggilan {
    final parts = nama.trim().split(RegExp(r'\s+'));
    return parts.first;
  }

  factory KmsPageModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawPengukuran = data['pengukuran_terakhir'];
    final rawRiwayat = data['riwayat_pengukuran'] ?? data['pengukuran'];
    List<KmsMeasurementModel> riwayatList = [];
    if (rawRiwayat is List) {
      riwayatList = rawRiwayat
          .whereType<Map<String, dynamic>>()
          .map(KmsMeasurementModel.fromJson)
          .toList();
    }
    if (riwayatList.isEmpty && rawPengukuran is Map<String, dynamic>) {
      riwayatList = [KmsMeasurementModel.fromJson(rawPengukuran)];
    }

    final rawImunisasi = data['imunisasi_vitamin'] is List
        ? data['imunisasi_vitamin'] as List<dynamic>
        : const [];
    final rawCharts = data['charts'] is Map<String, dynamic>
        ? data['charts'] as Map<String, dynamic>
        : const <String, dynamic>{};

    List<KmsChartPointModel> parsePoints(String key) {
      final list = rawCharts[key];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(KmsChartPointModel.fromJson)
            .toList();
      }
      return const [];
    }

    final int parsedId = int.tryParse('${data['id'] ?? 1}') ?? 1;

    return KmsPageModel(
      id: parsedId,
      kodeBalita: (data['kode_balita'] ??
              'BLT-${parsedId.toString().padLeft(3, '0')}')
          .toString(),
      nama: (data['nama'] ?? '-').toString(),
      nik: (data['nik'] ?? '-').toString(),
      jenisKelamin: (data['jenis_kelamin'] ?? 'L')
              .toString()
              .toUpperCase()
              .startsWith('P')
          ? 'P'
          : 'L',
      tanggalLahirLabel: (data['tanggal_lahir_label'] ?? '-').toString(),
      usiaSekarangLabel: (data['usia_sekarang_label'] ?? '-').toString(),
      namaOrangTua: (data['nama_orang_tua'] ?? '-').toString(),
      domisili: (data['domisili'] ?? '-').toString(),
      posyanduNama:
          (data['posyandu_nama'] ?? 'Posyandu Jambu 77 - Desa Rowo Indah')
              .toString(),
      notifCount: int.tryParse('${data['notif_count'] ?? 0}') ?? 0,
      fotoProfil: (data['foto_profil_url'] ?? data['foto_profil'])?.toString(),
      pengukuranTerakhir: rawPengukuran is Map<String, dynamic>
          ? KmsMeasurementModel.fromJson(rawPengukuran)
          : null,
      riwayatPengukuran: riwayatList,
      imunisasiVitaminList: rawImunisasi
          .whereType<Map<String, dynamic>>()
          .map(KmsImmunizationRecordModel.fromJson)
          .toList(),
      charts: {
        'tb-u': parsePoints('tb-u'),
        'bb-u': parsePoints('bb-u'),
        'bb-tb': parsePoints('bb-tb'),
      },
    );
  }
}