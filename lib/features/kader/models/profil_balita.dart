import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';

class ProfilBalita {
  final int id;
  final String kode;
  final String nama;
  final String nik;
  final String jenisKelamin;
  final String tanggalLahir;
  final int usiaBulan;
  final String orangTua;
  final String hubunganOrangTua;
  final String domisili;
  final String posyandu;
  final List<RiwayatPengukuran> pengukuran;
  final List<RiwayatLayanan> riwayatLayanan;
  final Map<String, GrowthChartModel> webGrowthCharts;

  /// URL foto profil dari server (nullable – gunakan fallback inisial jika null)
  final String? fotoProfil;

  /// Inisial nama balita untuk avatar fallback (mis. "MR" dari "Muhammad Rayyan")
  final String? inisial;

  const ProfilBalita({
    required this.id,
    required this.kode,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.usiaBulan,
    required this.orangTua,
    required this.hubunganOrangTua,
    required this.domisili,
    required this.posyandu,
    required this.pengukuran,
    required this.riwayatLayanan,
<<<<<<< HEAD
    this.fotoProfil,
    this.inisial,
  });

  factory ProfilBalita.fromJson(Map<String, dynamic> json) {
    // Ambil URL foto profil — coba foto_profil_url dulu (absolute), lalu foto_profil (path relatif)
    final rawUrl = json['foto_profil_url']?.toString().trim();
    final rawPath = json['foto_profil']?.toString().trim();
    final String? resolvedFoto = (rawUrl != null && rawUrl.isNotEmpty)
        ? rawUrl
        : (rawPath != null && rawPath.isNotEmpty)
            ? rawPath
            : null;

    // Inisial: ambil dari field 'inisial', atau generate dari nama jika tidak ada
    String? inisial = json['inisial']?.toString().trim();
    if (inisial == null || inisial.isEmpty) {
      final nama = '${json['nama'] ?? ''}';
      final parts = nama.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        inisial = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        inisial = parts[0][0].toUpperCase();
      }
    }

    return ProfilBalita(
      id: _toInt(json['id']),
      kode: '${json['kode_balita'] ?? '-'}',
      nama: '${json['nama'] ?? '-'}',
      nik: '${json['nik'] ?? '-'}',
      jenisKelamin: '${json['jenis_kelamin'] ?? 'L'}',
      tanggalLahir: '${json['tanggal_lahir'] ?? '-'}',
      usiaBulan: _toInt(json['usia_bulan']),
      orangTua: '${json['orang_tua'] ?? '-'}',
      hubunganOrangTua: '${json['hubungan_orang_tua'] ?? 'Orang Tua / Wali'}',
      domisili: '${json['domisili'] ?? '-'}',
      posyandu: '${json['posyandu_nama'] ?? '-'}',
      pengukuran: (json['pengukuran'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RiwayatPengukuran.fromJson)
          .toList(),
      riwayatLayanan: (json['riwayat_layanan'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RiwayatLayanan.fromJson)
          .toList(),
      fotoProfil: resolvedFoto,
      inisial: inisial,
    );
  }
=======
    this.webGrowthCharts = const {},
  });

  String get namaPanggilan {
    final names = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty);
    if (names.isEmpty) return 'Anak';
    return names.length > 1 ? names.elementAt(1) : names.first;
  }

  factory ProfilBalita.fromJson(Map<String, dynamic> json) => ProfilBalita(
    id: _toInt(json['id']),
    kode: '${json['kode_balita'] ?? '-'}',
    nama: '${json['nama'] ?? '-'}',
    nik: '${json['nik'] ?? '-'}',
    jenisKelamin: '${json['jenis_kelamin'] ?? 'L'}',
    tanggalLahir: '${json['tanggal_lahir'] ?? '-'}',
    usiaBulan: _toInt(json['usia_bulan']),
    orangTua: '${json['orang_tua'] ?? '-'}',
    hubunganOrangTua: '${json['hubungan_orang_tua'] ?? 'Orang Tua / Wali'}',
    domisili: '${json['domisili'] ?? '-'}',
    posyandu: '${json['posyandu_nama'] ?? '-'}',
    pengukuran: (json['pengukuran'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RiwayatPengukuran.fromJson)
        .toList(),
    riwayatLayanan: (json['riwayat_layanan'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RiwayatLayanan.fromJson)
        .toList(),
    webGrowthCharts: _parseWebGrowthCharts(json['growth_charts']),
  );
>>>>>>> 0644a345d452c13e17b02027a031602458fb3161
}

Map<String, GrowthChartModel> _parseWebGrowthCharts(dynamic value) {
  if (value is! Map<String, dynamic>) return const {};

  return value.map((key, chart) {
    return MapEntry(
      key,
      GrowthChartModel.fromJson(
        key,
        chart is Map<String, dynamic> ? chart : const {},
      ),
    );
  });
}

class RiwayatLayanan {
  final int id;
  final String jenis;
  final String nama;
  final String tanggal;
  final String status;
  final String petugas;

  const RiwayatLayanan({
    required this.id,
    required this.jenis,
    required this.nama,
    required this.tanggal,
    required this.status,
    required this.petugas,
  });

  factory RiwayatLayanan.fromJson(Map<String, dynamic> json) => RiwayatLayanan(
    id: _toInt(json['id']),
    jenis: '${json['jenis'] ?? 'imunisasi'}',
    nama: '${json['nama'] ?? '-'}',
    tanggal: '${json['tanggal'] ?? '-'}',
    status: '${json['status'] ?? 'Tercatat'}',
    petugas: '${json['petugas'] ?? 'Kader Posyandu'}',
  );
}

class RiwayatPengukuran {
  final int usiaBulan;
  final String tanggal;
  final bool terverifikasi;
  final double tinggi;
  final double berat;
  final double lila;
  final double lingkarKepala;
  final double? zScore;
  final String status;

  const RiwayatPengukuran({
    required this.usiaBulan,
    required this.tanggal,
    required this.terverifikasi,
    required this.tinggi,
    required this.berat,
    required this.lila,
    required this.lingkarKepala,
    required this.zScore,
    required this.status,
  });

  factory RiwayatPengukuran.fromJson(Map<String, dynamic> json) =>
      RiwayatPengukuran(
        usiaBulan: _toInt(json['usia_bulan']),
        tanggal: '${json['tanggal'] ?? '-'}',
        terverifikasi: json['is_verified'] == true,
        tinggi: _toDouble(json['tinggi_badan']),
        berat: _toDouble(json['berat_badan']),
        lila: _toDouble(json['lingkar_lengan_atas']),
        lingkarKepala: _toDouble(json['lingkar_kepala']),
        zScore: json['z_score'] == null ? null : _toDouble(json['z_score']),
        status: '${json['status_pertumbuhan'] ?? 'Belum ditentukan'}',
      );
}

int _toInt(dynamic value) => int.tryParse('$value') ?? 0;

double _toDouble(dynamic value) => double.tryParse('$value') ?? 0;
