// File: lib/features/orang_tua/models/kms_model.dart
import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';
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
  final Map<String, GrowthChartModel> growthCharts;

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
    this.growthCharts = const {},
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
    final parsedLatest = rawPengukuran is Map<String, dynamic>
        ? KmsMeasurementModel.fromJson(rawPengukuran)
        : null;
    final verifiedLatest =
        (parsedLatest != null && parsedLatest.isVerified) ? parsedLatest : null;

    final rawRiwayat = data['riwayat_pengukuran'] ?? data['pengukuran'];
    List<KmsMeasurementModel> riwayatList = [];
    if (rawRiwayat is List) {
      riwayatList = rawRiwayat
          .whereType<Map<String, dynamic>>()
          .map(KmsMeasurementModel.fromJson)
          .where((m) => m.isVerified)
          .toList();
    }
    if (riwayatList.isEmpty && verifiedLatest != null) {
      riwayatList = [verifiedLatest];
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

    final isBoy = (data['jenis_kelamin'] ?? 'L')
            .toString()
            .toUpperCase()
            .startsWith('P') ==
        false;
    final parsedCharts = {
      'tb-u': parsePoints('tb-u'),
      'bb-u': parsePoints('bb-u'),
      'bb-tb': parsePoints('bb-tb'),
    };
    final rawGrowthCharts = _parseOrtuGrowthCharts(data['growth_charts']);
    final effectiveGrowthCharts = rawGrowthCharts.isNotEmpty
        ? rawGrowthCharts
        : _buildFallbackGrowthCharts(
            isBoy: isBoy,
            riwayat: riwayatList,
            charts: parsedCharts,
          );

    return KmsPageModel(
      id: parsedId,
      kodeBalita: (data['kode_balita'] ??
              'BLT-${parsedId.toString().padLeft(3, '0')}')
          .toString(),
      nama: (data['nama'] ?? '-').toString(),
      nik: (data['nik'] ?? '-').toString(),
      jenisKelamin: isBoy ? 'L' : 'P',
      tanggalLahirLabel: (data['tanggal_lahir_label'] ?? '-').toString(),
      usiaSekarangLabel: (data['usia_sekarang_label'] ?? '-').toString(),
      namaOrangTua: (data['nama_orang_tua'] ?? '-').toString(),
      domisili: (data['domisili'] ?? '-').toString(),
      posyanduNama:
          (data['posyandu_nama'] ?? 'Posyandu Terpadu').toString(),
      notifCount: int.tryParse('${data['notif_count'] ?? 0}') ?? 0,
      fotoProfil: (data['foto_profil_url'] ?? data['foto_profil'])?.toString(),
      pengukuranTerakhir: verifiedLatest,
      riwayatPengukuran: riwayatList,
      imunisasiVitaminList: rawImunisasi
          .whereType<Map<String, dynamic>>()
          .map(KmsImmunizationRecordModel.fromJson)
          .toList(),
      charts: parsedCharts,
      growthCharts: effectiveGrowthCharts,
    );
  }
}

Map<String, GrowthChartModel> _parseOrtuGrowthCharts(dynamic value) {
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

Map<String, GrowthChartModel> _buildFallbackGrowthCharts({
  required bool isBoy,
  required List<KmsMeasurementModel> riwayat,
  required Map<String, List<KmsChartPointModel>> charts,
}) {
  final gender = isBoy ? 'L' : 'P';
  final genderLabel = isBoy ? 'Anak Laki-Laki' : 'Anak Perempuan';

  double parseAgeMonths(String usiaLabel, int fallbackIdx) {
    final match = RegExp(r'(\d+)').firstMatch(usiaLabel);
    if (match != null) {
      return (double.tryParse(match.group(1)!) ?? fallbackIdx.toDouble())
          .clamp(0.0, 24.0);
    }
    return fallbackIdx.toDouble().clamp(0.0, 24.0);
  }

  // TB/U (0-24 bln, 40-100 cm -> y = 100 - cm)
  const months = [0.0, 3.0, 6.0, 9.0, 12.0, 15.0, 18.0, 21.0, 24.0];
  const tbSd3 = [55.0, 66.0, 73.0, 78.0, 82.5, 86.5, 90.0, 93.0, 96.0];
  const tbSd2 = [53.2, 64.0, 71.0, 76.0, 80.0, 84.0, 87.0, 90.0, 93.0];
  const tbSd0 = [49.5, 60.0, 67.0, 71.5, 75.0, 78.5, 81.5, 84.0, 86.5];
  const tbSdM2 = [45.8, 56.0, 62.5, 66.5, 70.0, 73.0, 75.5, 78.0, 80.0];
  const tbSdM3 = [44.0, 54.0, 60.5, 64.5, 67.5, 70.0, 72.5, 74.5, 76.5];

  List<GrowthChartCoordinate> toCoords(List<double> ys, double maxY) => List.generate(
        months.length,
        (i) => GrowthChartCoordinate(x: months[i], y: maxY - ys[i]),
      );

  List<GrowthChartCoordinate> toPoly(
    List<double> upper,
    List<double> lower,
    double maxY,
  ) =>
      [
        ...List.generate(
          months.length,
          (i) => GrowthChartCoordinate(x: months[i], y: maxY - upper[i]),
        ),
        ...List.generate(
          months.length,
          (i) => GrowthChartCoordinate(
            x: months[months.length - 1 - i],
            y: maxY - lower[months.length - 1 - i],
          ),
        ),
      ];

  final tbPoints = <GrowthChartCoordinate>[];
  if (riwayat.isNotEmpty) {
    final sorted = List<KmsMeasurementModel>.from(riwayat.reversed);
    for (int i = 0; i < sorted.length; i++) {
      final m = sorted[i];
      final age = parseAgeMonths(m.usiaLabel, i);
      if (m.tinggiBadan > 0) {
        tbPoints.add(
          GrowthChartCoordinate(
            x: age,
            y: (100.0 - m.tinggiBadan).clamp(0.0, 60.0),
            tooltip: '${m.tinggiBadan.toStringAsFixed(1)} cm (${m.usiaLabel})',
          ),
        );
      }
    }
  } else {
    for (final p in (charts['tb-u'] ?? const <KmsChartPointModel>[])) {
      if (p.y > 10) {
        tbPoints.add(
          GrowthChartCoordinate(
            x: p.x.clamp(0.0, 24.0),
            y: (100.0 - p.y).clamp(0.0, 60.0),
            tooltip: '${p.y.toStringAsFixed(1)} cm',
          ),
        );
      }
    }
  }

  final tbChart = GrowthChartModel(
    key: 'tb-u',
    label: 'TB/U',
    subLabel: 'Tinggi Badan menurut Umur',
    description: 'Standar baku antropometri WHO & Kemenkes RI.',
    chartTitle: 'Panjang Badan Menurut Umur (0 - 24 Bulan)',
    standardTag: 'STANDAR PERTUMBUHAN ANAK (WHO GROWTH STANDARDS)',
    gender: gender,
    genderLabel: genderLabel,
    xAxisTitle: 'Umur (Bulan dan Tahun)',
    yAxisTitle: 'Tinggi Badan (cm)',
    note: '* Standar baku WHO Child Growth Standards (Kemenkes / Buku KIA). Garis -2 SD adalah batas stunting.',
    emptyTitle: 'Belum ada data pengukuran',
    emptyCopy: 'Data titik pengukuran belum tersedia.',
    bounds: const GrowthChartBounds(left: 0, right: 24, top: 0, bottom: 60),
    points: tbPoints,
    xTicks: const [
      GrowthChartAxisTick(position: 0, label: '0'),
      GrowthChartAxisTick(position: 3, label: '3'),
      GrowthChartAxisTick(position: 6, label: '6'),
      GrowthChartAxisTick(position: 9, label: '9'),
      GrowthChartAxisTick(position: 12, label: '1 thn (12)', tone: 'year'),
      GrowthChartAxisTick(position: 15, label: '15'),
      GrowthChartAxisTick(position: 18, label: '18'),
      GrowthChartAxisTick(position: 21, label: '21'),
      GrowthChartAxisTick(position: 24, label: '2 thn (24)', tone: 'year'),
    ],
    yTicks: List.generate(
      13,
      (i) {
        final cm = 40 + i * 5;
        return GrowthChartAxisTick(position: 100.0 - cm, label: '$cm');
      },
    ),
    xMinorGrid: List.generate(
      25,
      (m) => GrowthChartGridline(
        position: m.toDouble(),
        isYear: m == 12 || m == 24,
        isMajor: m % 3 == 0,
        value: m,
      ),
    ),
    yMinorGrid: List.generate(
      13,
      (i) {
        final cm = 40 + i * 5;
        return GrowthChartGridline(
          position: 100.0 - cm,
          isMajor: cm % 10 == 0,
          value: cm,
        );
      },
    ),
    curvedZones: [
      GrowthChartZone(type: 'normal', points: toPoly(tbSd2, tbSdM2, 100.0)),
      GrowthChartZone(type: 'warning', points: toPoly(tbSdM2, tbSdM3, 100.0)),
      GrowthChartZone(
        type: 'danger',
        points: toPoly(tbSdM3, List.filled(months.length, 40.0), 100.0),
      ),
    ],
    whoCurves: [
      GrowthChartCurve(
        label: '+3 SD',
        shortLabel: '3',
        tone: 'black',
        points: toCoords(tbSd3, 100.0),
        end: GrowthChartCoordinate(x: 24, y: 100.0 - tbSd3.last),
      ),
      GrowthChartCurve(
        label: '+2 SD',
        shortLabel: '2',
        tone: 'red',
        points: toCoords(tbSd2, 100.0),
        end: GrowthChartCoordinate(x: 24, y: 100.0 - tbSd2.last),
      ),
      GrowthChartCurve(
        label: '0 (Med)',
        shortLabel: '0',
        tone: 'green',
        points: toCoords(tbSd0, 100.0),
        end: GrowthChartCoordinate(x: 24, y: 100.0 - tbSd0.last),
      ),
      GrowthChartCurve(
        label: '-2 SD',
        shortLabel: '-2',
        tone: 'red',
        points: toCoords(tbSdM2, 100.0),
        end: GrowthChartCoordinate(x: 24, y: 100.0 - tbSdM2.last),
      ),
      GrowthChartCurve(
        label: '-3 SD',
        shortLabel: '-3',
        tone: 'black',
        points: toCoords(tbSdM3, 100.0),
        end: GrowthChartCoordinate(x: 24, y: 100.0 - tbSdM3.last),
      ),
    ],
    legends: const [
      GrowthChartLegend(tone: 'point', label: 'Hasil Pengukuran Balita'),
      GrowthChartLegend(tone: 'normal', label: 'Normal (-2 s/d +2 SD)'),
      GrowthChartLegend(tone: 'warning', label: 'Pendek / Stunting (-3 s/d -2 SD)'),
      GrowthChartLegend(tone: 'danger', label: 'Sangat Pendek (< -3 SD)'),
    ],
  );

  // BB/U (0-24 bln, 2-20 kg -> y = 20 - kg)
  const bbSd3 = [5.0, 8.8, 10.6, 11.8, 13.0, 14.0, 15.0, 16.0, 17.0];
  const bbSd2 = [4.4, 8.0, 9.8, 10.9, 12.0, 13.0, 13.8, 14.7, 15.5];
  const bbSd0 = [3.3, 6.4, 7.9, 8.9, 9.6, 10.3, 10.9, 11.5, 12.2];
  const bbSdM2 = [2.5, 5.0, 6.4, 7.1, 7.7, 8.3, 8.8, 9.2, 9.7];
  const bbSdM3 = [2.1, 4.4, 5.7, 6.4, 6.9, 7.4, 7.8, 8.2, 8.6];

  final bbPoints = <GrowthChartCoordinate>[];
  if (riwayat.isNotEmpty) {
    final sorted = List<KmsMeasurementModel>.from(riwayat.reversed);
    for (int i = 0; i < sorted.length; i++) {
      final m = sorted[i];
      final age = parseAgeMonths(m.usiaLabel, i);
      if (m.beratBadan > 0) {
        bbPoints.add(
          GrowthChartCoordinate(
            x: age,
            y: (20.0 - m.beratBadan).clamp(0.0, 18.0),
            tooltip: '${m.beratBadan.toStringAsFixed(1)} kg (${m.usiaLabel})',
          ),
        );
      }
    }
  }

  final bbChart = GrowthChartModel(
    key: 'bb-u',
    label: 'BB/U',
    subLabel: 'Berat/Umur',
    description: 'Standar baku antropometri WHO & Kemenkes RI.',
    chartTitle: 'Berat Badan Menurut Umur (0 - 24 Bulan)',
    standardTag: 'STANDAR PERTUMBUHAN ANAK (WHO GROWTH STANDARDS)',
    gender: gender,
    genderLabel: genderLabel,
    xAxisTitle: 'Umur (Bulan dan Tahun)',
    yAxisTitle: 'Berat Badan (kg)',
    note: '* Standar baku WHO Child Growth Standards (Kemenkes / Buku KIA).',
    emptyTitle: 'Belum ada data pengukuran',
    emptyCopy: 'Data titik pengukuran belum tersedia.',
    bounds: const GrowthChartBounds(left: 0, right: 24, top: 0, bottom: 18),
    points: bbPoints,
    xTicks: tbChart.xTicks,
    yTicks: List.generate(
      10,
      (i) {
        final kg = 2 + i * 2;
        return GrowthChartAxisTick(position: 20.0 - kg, label: '$kg');
      },
    ),
    xMinorGrid: tbChart.xMinorGrid,
    yMinorGrid: List.generate(
      10,
      (i) {
        final kg = 2 + i * 2;
        return GrowthChartGridline(
          position: 20.0 - kg,
          isMajor: kg % 4 == 0,
          value: kg,
        );
      },
    ),
    curvedZones: [
      GrowthChartZone(type: 'normal', points: toPoly(bbSd2, bbSdM2, 20.0)),
      GrowthChartZone(type: 'warning', points: toPoly(bbSdM2, bbSdM3, 20.0)),
      GrowthChartZone(
        type: 'danger',
        points: toPoly(bbSdM3, List.filled(months.length, 2.0), 20.0),
      ),
    ],
    whoCurves: [
      GrowthChartCurve(
        label: '+3 SD',
        shortLabel: '3',
        tone: 'black',
        points: toCoords(bbSd3, 20.0),
        end: GrowthChartCoordinate(x: 24, y: 20.0 - bbSd3.last),
      ),
      GrowthChartCurve(
        label: '+2 SD',
        shortLabel: '2',
        tone: 'red',
        points: toCoords(bbSd2, 20.0),
        end: GrowthChartCoordinate(x: 24, y: 20.0 - bbSd2.last),
      ),
      GrowthChartCurve(
        label: '0 (Med)',
        shortLabel: '0',
        tone: 'green',
        points: toCoords(bbSd0, 20.0),
        end: GrowthChartCoordinate(x: 24, y: 20.0 - bbSd0.last),
      ),
      GrowthChartCurve(
        label: '-2 SD',
        shortLabel: '-2',
        tone: 'red',
        points: toCoords(bbSdM2, 20.0),
        end: GrowthChartCoordinate(x: 24, y: 20.0 - bbSdM2.last),
      ),
      GrowthChartCurve(
        label: '-3 SD',
        shortLabel: '-3',
        tone: 'black',
        points: toCoords(bbSdM3, 20.0),
        end: GrowthChartCoordinate(x: 24, y: 20.0 - bbSdM3.last),
      ),
    ],
    legends: const [
      GrowthChartLegend(tone: 'point', label: 'Hasil Pengukuran Balita'),
      GrowthChartLegend(tone: 'normal', label: 'Berat Badan Normal'),
      GrowthChartLegend(tone: 'warning', label: 'Berat Badan Kurang'),
      GrowthChartLegend(tone: 'danger', label: 'Berat Badan Sangat Kurang'),
    ],
  );

  // BB/TB (45-110 cm, 2-22 kg -> y = 22 - kg)
  const heights = [45.0, 55.0, 65.0, 75.0, 85.0, 95.0, 105.0, 110.0];
  const bbtbSd3 = [3.3, 5.8, 9.2, 12.1, 14.8, 17.5, 20.6, 22.0];
  const bbtbSd2 = [3.0, 5.3, 8.4, 11.1, 13.6, 16.0, 18.8, 20.4];
  const bbtbSd0 = [2.4, 4.5, 7.1, 9.4, 11.5, 13.7, 16.1, 17.5];
  const bbtbSdM2 = [2.0, 3.8, 6.0, 7.9, 9.7, 11.6, 13.6, 14.8];
  const bbtbSdM3 = [1.8, 3.4, 5.5, 7.2, 8.9, 10.6, 12.5, 13.6];

  List<GrowthChartCoordinate> toBbtbCoords(List<double> ys) => List.generate(
        heights.length,
        (i) => GrowthChartCoordinate(x: heights[i], y: (22.0 - ys[i]).clamp(0.0, 20.0)),
      );

  List<GrowthChartCoordinate> toBbtbPoly(List<double> upper, List<double> lower) => [
        ...List.generate(
          heights.length,
          (i) => GrowthChartCoordinate(x: heights[i], y: (22.0 - upper[i]).clamp(0.0, 20.0)),
        ),
        ...List.generate(
          heights.length,
          (i) => GrowthChartCoordinate(
            x: heights[heights.length - 1 - i],
            y: (22.0 - lower[heights.length - 1 - i]).clamp(0.0, 20.0),
          ),
        ),
      ];

  final bbtbPoints = <GrowthChartCoordinate>[];
  if (riwayat.isNotEmpty) {
    final sorted = List<KmsMeasurementModel>.from(riwayat.reversed);
    for (final m in sorted) {
      if (m.tinggiBadan > 0 && m.beratBadan > 0) {
        bbtbPoints.add(
          GrowthChartCoordinate(
            x: m.tinggiBadan.clamp(45.0, 110.0),
            y: (22.0 - m.beratBadan).clamp(0.0, 20.0),
            tooltip: '${m.beratBadan.toStringAsFixed(1)} kg / ${m.tinggiBadan.toStringAsFixed(1)} cm',
          ),
        );
      }
    }
  }

  final bbtbChart = GrowthChartModel(
    key: 'bb-tb',
    label: 'BB/TB',
    subLabel: 'Berat/Panjang-Tinggi',
    description: 'Standar baku antropometri WHO & Kemenkes RI.',
    chartTitle: 'Berat Badan Menurut Panjang Badan (45 - 110 cm)',
    standardTag: 'STANDAR PERTUMBUHAN ANAK (WHO GROWTH STANDARDS)',
    gender: gender,
    genderLabel: genderLabel,
    xAxisTitle: 'Panjang / Tinggi Badan (cm)',
    yAxisTitle: 'Berat Badan (kg)',
    note: '* Standar baku WHO Child Growth Standards (Kemenkes / Buku KIA).',
    emptyTitle: 'Belum ada data pengukuran',
    emptyCopy: 'Data titik pengukuran belum tersedia.',
    bounds: const GrowthChartBounds(left: 45, right: 110, top: 0, bottom: 20),
    points: bbtbPoints,
    xTicks: const [
      GrowthChartAxisTick(position: 45, label: '45'),
      GrowthChartAxisTick(position: 55, label: '55'),
      GrowthChartAxisTick(position: 65, label: '65'),
      GrowthChartAxisTick(position: 75, label: '75'),
      GrowthChartAxisTick(position: 85, label: '85'),
      GrowthChartAxisTick(position: 95, label: '95'),
      GrowthChartAxisTick(position: 105, label: '105'),
    ],
    yTicks: List.generate(
      11,
      (i) {
        final kg = 2 + i * 2;
        return GrowthChartAxisTick(position: 22.0 - kg, label: '$kg');
      },
    ),
    xMinorGrid: List.generate(
      14,
      (i) {
        final cm = 45 + i * 5;
        return GrowthChartGridline(
          position: cm.toDouble(),
          isMajor: cm % 10 == 0,
          value: cm,
        );
      },
    ),
    yMinorGrid: List.generate(
      11,
      (i) {
        final kg = 2 + i * 2;
        return GrowthChartGridline(
          position: 22.0 - kg,
          isMajor: kg % 4 == 0,
          value: kg,
        );
      },
    ),
    curvedZones: [
      GrowthChartZone(type: 'normal', points: toBbtbPoly(bbtbSd2, bbtbSdM2)),
      GrowthChartZone(type: 'warning', points: toBbtbPoly(bbtbSdM2, bbtbSdM3)),
      GrowthChartZone(
        type: 'danger',
        points: toBbtbPoly(bbtbSdM3, List.filled(heights.length, 2.0)),
      ),
    ],
    whoCurves: [
      GrowthChartCurve(
        label: '+3 SD',
        shortLabel: '3',
        tone: 'black',
        points: toBbtbCoords(bbtbSd3),
        end: GrowthChartCoordinate(x: 110, y: (22.0 - bbtbSd3.last).clamp(0.0, 20.0)),
      ),
      GrowthChartCurve(
        label: '+2 SD',
        shortLabel: '2',
        tone: 'red',
        points: toBbtbCoords(bbtbSd2),
        end: GrowthChartCoordinate(x: 110, y: (22.0 - bbtbSd2.last).clamp(0.0, 20.0)),
      ),
      GrowthChartCurve(
        label: '0 (Med)',
        shortLabel: '0',
        tone: 'green',
        points: toBbtbCoords(bbtbSd0),
        end: GrowthChartCoordinate(x: 110, y: (22.0 - bbtbSd0.last).clamp(0.0, 20.0)),
      ),
      GrowthChartCurve(
        label: '-2 SD',
        shortLabel: '-2',
        tone: 'red',
        points: toBbtbCoords(bbtbSdM2),
        end: GrowthChartCoordinate(x: 110, y: (22.0 - bbtbSdM2.last).clamp(0.0, 20.0)),
      ),
      GrowthChartCurve(
        label: '-3 SD',
        shortLabel: '-3',
        tone: 'black',
        points: toBbtbCoords(bbtbSdM3),
        end: GrowthChartCoordinate(x: 110, y: (22.0 - bbtbSdM3.last).clamp(0.0, 20.0)),
      ),
    ],
    legends: const [
      GrowthChartLegend(tone: 'point', label: 'Hasil Pengukuran Balita'),
      GrowthChartLegend(tone: 'normal', label: 'Gizi Baik (Normal)'),
      GrowthChartLegend(tone: 'warning', label: 'Gizi Kurang'),
      GrowthChartLegend(tone: 'danger', label: 'Gizi Buruk'),
    ],
  );

  return {
    'tb-u': tbChart,
    'bb-u': bbChart,
    'bb-tb': bbtbChart,
  };
}