/// Menyimpan semua metadata, koordinat, kurva, dan legenda satu grafik KMS.
class GrowthChartModel {
  final String key;
  final String label;
  final String subLabel;
  final String description;
  final String chartTitle;
  final String standardTag;
  final String gender;
  final String genderLabel;
  final String xAxisTitle;
  final String yAxisTitle;
  final String note;
  final String emptyTitle;
  final String emptyCopy;
  final GrowthChartBounds bounds;
  final List<GrowthChartCoordinate> points;
  final List<GrowthChartAxisTick> xTicks;
  final List<GrowthChartAxisTick> yTicks;
  final List<GrowthChartGridline> xMinorGrid;
  final List<GrowthChartGridline> yMinorGrid;
  final List<GrowthChartZone> curvedZones;
  final List<GrowthChartCurve> whoCurves;
  final List<GrowthChartLegend> legends;
  final String pointDensity;
  final double pointRadius;
  final double latestPointRadius;
  final double hitRadius;

  /// Membuat model grafik dari metadata dan seri yang sudah dinormalisasi.
  const GrowthChartModel({
    required this.key,
    required this.label,
    required this.subLabel,
    required this.description,
    required this.chartTitle,
    required this.standardTag,
    required this.gender,
    required this.genderLabel,
    required this.xAxisTitle,
    required this.yAxisTitle,
    required this.note,
    required this.emptyTitle,
    required this.emptyCopy,
    required this.bounds,
    required this.points,
    required this.xTicks,
    required this.yTicks,
    required this.xMinorGrid,
    required this.yMinorGrid,
    required this.curvedZones,
    required this.whoCurves,
    required this.legends,
    this.pointDensity = 'medium',
    this.pointRadius = 2.2,
    this.latestPointRadius = 3.5,
    this.hitRadius = 6.0,
  });

  /// Menandai apakah grafik memiliki kurva acuan WHO untuk digambar.
  bool get hasWhoCurves => whoCurves.isNotEmpty;

  /// Mengembalikan indeks titik pengukuran terbaru (`isLatest`), atau titik terakhir jika tidak ditandai.
  int get latestPointIndex {
    if (points.isEmpty) return -1;
    final explicitIndex = points.lastIndexWhere((point) => point.isLatest);
    return explicitIndex >= 0 ? explicitIndex : points.length - 1;
  }

  /// Membaca seri grafik dari payload respons KMS server.
  factory GrowthChartModel.fromJson(String key, Map<String, dynamic> json) {
    final bounds = _growthChartMap(json['chartBounds']);
    final parsedPoints = _growthChartMaps(json['points'])
        .map(GrowthChartCoordinate.fromJson)
        .toList(growable: false);
    final rawDensity = _growthChartString(json['pointDensity']).trim();
    final pointDensity = switch (rawDensity) {
      'sparse' || 'medium' || 'dense' => rawDensity,
      _ => parsedPoints.length <= 12
          ? 'sparse'
          : parsedPoints.length <= 36
          ? 'medium'
          : 'dense',
    };

    return GrowthChartModel(
      key: key,
      label: _growthChartString(json['label']),
      subLabel: _growthChartString(json['subLabel']),
      description: _growthChartString(json['description']),
      chartTitle: _growthChartString(json['chartTitle']),
      standardTag: _growthChartString(json['standardTag']),
      gender: _growthChartString(json['gender']),
      genderLabel: _growthChartString(json['genderLabel']),
      xAxisTitle: _growthChartString(json['xAxisTitle']),
      yAxisTitle: _growthChartString(json['yAxisTitle']),
      note: _growthChartString(json['note']),
      emptyTitle: _growthChartString(json['emptyTitle']),
      emptyCopy: _growthChartString(json['emptyCopy']),
      bounds: GrowthChartBounds.fromJson(bounds),
      points: parsedPoints,
      // Konversi label umur horizontal ke tick sumbu X.
      xTicks: _growthChartMaps(json['xTicks'])
          .map((tick) => GrowthChartAxisTick.fromJson(tick, 'x'))
          .toList(growable: false),
      // Konversi label tinggi atau berat ke tick sumbu Y.
      yTicks: _growthChartMaps(json['yTicks'])
          .map((tick) => GrowthChartAxisTick.fromJson(tick, 'y'))
          .toList(growable: false),
      // Baca garis bantu vertikal jika server mengirim grid minor.
      xMinorGrid: _growthChartMaps(json['xMinorGrid'])
          .map((line) => GrowthChartGridline.fromJson(line, 'x'))
          .toList(growable: false),
      // Baca garis bantu horizontal untuk plot grafik.
      yMinorGrid: _growthChartMaps(json['yMinorGrid'])
          .map((line) => GrowthChartGridline.fromJson(line, 'y'))
          .toList(growable: false),
      curvedZones: _growthChartMaps(json['curvedZones'])
          .map(GrowthChartZone.fromJson)
          .toList(growable: false),
      whoCurves: _growthChartMaps(json['whoCurves'])
          .map(GrowthChartCurve.fromJson)
          .toList(growable: false),
      legends: _growthChartMaps(json['legends'])
          .map(GrowthChartLegend.fromJson)
          .toList(growable: false),
      pointDensity: pointDensity,
      pointRadius: _growthChartNumber(
        json['pointRadius'],
        switch (pointDensity) {
          'sparse' => 3.0,
          'dense' => 1.6,
          _ => 2.2,
        },
      ),
      latestPointRadius: _growthChartNumber(
        json['latestPointRadius'],
        switch (pointDensity) {
          'sparse' => 4.2,
          'dense' => 2.7,
          _ => 3.5,
        },
      ),
      hitRadius: _growthChartNumber(
        json['hitRadius'],
        switch (pointDensity) {
          'sparse' => 7.0,
          'dense' => 3.8,
          _ => 6.0,
        },
      ),
    );
  }
}

/// Menetapkan rentang data minimum dan maksimum pada bidang grafik.
class GrowthChartBounds {
  final double left;
  final double right;
  final double top;
  final double bottom;

  /// Membuat batas grafik dengan ukuran baku KMS sebagai nilai awal.
  const GrowthChartBounds({
    this.left = 68,
    this.right = 860,
    this.top = 28,
    this.bottom = 318,
  });

  /// Membaca batas plot dari respons dan memakai nilai baku jika kosong.
  factory GrowthChartBounds.fromJson(Map<String, dynamic> json) =>
      GrowthChartBounds(
        left: _growthChartNumber(json['left'], 68),
        right: _growthChartNumber(json['right'], 860),
        top: _growthChartNumber(json['top'], 28),
        bottom: _growthChartNumber(json['bottom'], 318),
      );
}

/// Menyimpan satu pasangan koordinat grafik, teks tooltip, dan penanda terbaru.
class GrowthChartCoordinate {
  final double x;
  final double y;
  final String tooltip;
  final bool isLatest;

  /// Membuat titik grafik dengan tooltip dan penanda terbaru opsional.
  const GrowthChartCoordinate({
    required this.x,
    required this.y,
    this.tooltip = '',
    this.isLatest = false,
  });

  /// Membaca koordinat titik dari objek respons server.
  factory GrowthChartCoordinate.fromJson(Map<String, dynamic> json) =>
      GrowthChartCoordinate(
        x: _growthChartNumber(json['x']),
        y: _growthChartNumber(json['y']),
        tooltip: _growthChartString(json['tooltip']),
        isLatest: json['isLatest'] == true || json['is_latest'] == true,
      );

  /// Mengurai string koordinat SVG menjadi titik yang dapat dilukis.
  static List<GrowthChartCoordinate> fromPolyline(dynamic value) {
    if (value is! String || value.trim().isEmpty) return const [];

    return value
        .trim()
        .split(RegExp(r'\s+'))
        .map((pair) {
          // Abaikan pasangan koordinat yang format atau angkanya tidak valid.
          final coordinates = pair.split(',');
          if (coordinates.length != 2) return null;

          final x = double.tryParse(coordinates[0]);
          final y = double.tryParse(coordinates[1]);
          if (x == null || y == null) return null;

          return GrowthChartCoordinate(x: x, y: y);
        })
        .whereType<GrowthChartCoordinate>()
        .toList(growable: false);
  }
}

/// Menyimpan posisi, label, dan warna satu tanda pada sumbu grafik.
class GrowthChartAxisTick {
  final double position;
  final String label;
  final String tone;

  /// Membuat tick sumbu dengan warna netral sebagai nilai bawaan.
  const GrowthChartAxisTick({
    required this.position,
    required this.label,
    this.tone = 'neutral',
  });

  /// Membaca posisi dan label tick sesuai sumbu X atau Y.
  factory GrowthChartAxisTick.fromJson(
    Map<String, dynamic> json,
    String axis,
  ) => GrowthChartAxisTick(
    position: _growthChartNumber(json[axis]),
    label: _growthChartString(json['label']),
    tone: _growthChartString(json['tone'], fallback: 'neutral'),
  );
}

/// Menyimpan posisi dan tingkat prioritas satu garis bantu grafik.
class GrowthChartGridline {
  final double position;
  final bool isYear;
  final bool isStep;
  final bool isMajor;
  final int value;

  /// Membuat garis bantu dengan penanda interval opsional.
  const GrowthChartGridline({
    required this.position,
    this.isYear = false,
    this.isStep = false,
    this.isMajor = false,
    this.value = 0,
  });

  /// Membaca garis bantu dan metadata interval dari respons server.
  factory GrowthChartGridline.fromJson(
    Map<String, dynamic> json,
    String axis,
  ) => GrowthChartGridline(
    position: _growthChartNumber(json[axis]),
    isYear: json['isYear'] == true,
    isStep: json['isStep'] == true,
    isMajor: json['isMajor'] == true,
    value: int.tryParse('${json['val'] ?? json['month'] ?? 0}') ?? 0,
  );
}

/// Menyimpan bidang warna zona status pada grafik pertumbuhan.
class GrowthChartZone {
  final String type;
  final List<GrowthChartCoordinate> points;

  /// Membuat zona dengan jenis status dan titik pembatasnya.
  const GrowthChartZone({required this.type, required this.points});

  /// Mengubah data zona server menjadi daftar koordinat plot.
  factory GrowthChartZone.fromJson(Map<String, dynamic> json) =>
      GrowthChartZone(
        type: _growthChartString(json['type']),
        points: GrowthChartCoordinate.fromPolyline(json['points']),
      );
}

/// Menyimpan kurva acuan WHO beserta label dan koordinat ujungnya.
class GrowthChartCurve {
  final String label;
  final String shortLabel;
  final String tone;
  final List<GrowthChartCoordinate> points;
  final GrowthChartCoordinate end;

  /// Membuat kurva dengan gaya, titik koordinat, dan labelnya.
  const GrowthChartCurve({
    required this.label,
    required this.shortLabel,
    required this.tone,
    required this.points,
    required this.end,
  });

  /// Membaca kurva WHO dan label ujungnya dari payload server.
  factory GrowthChartCurve.fromJson(Map<String, dynamic> json) =>
      GrowthChartCurve(
        label: _growthChartString(json['label']),
        shortLabel: _growthChartString(json['short']),
        tone: _growthChartString(json['tone']),
        points: GrowthChartCoordinate.fromPolyline(json['points']),
        end: GrowthChartCoordinate.fromJson(_growthChartMap(json['end'])),
      );
}

/// Menyimpan warna dan keterangan satu entri legenda grafik.
class GrowthChartLegend {
  final String tone;
  final String label;

  /// Membuat entri legenda dengan warna kategori dan label.
  const GrowthChartLegend({required this.tone, required this.label});

  /// Membaca label legenda dari payload grafik KMS.
  factory GrowthChartLegend.fromJson(Map<String, dynamic> json) =>
      GrowthChartLegend(
        tone: _growthChartString(json['tone']),
        label: _growthChartString(json['label']),
      );
}

/// Mengambil objek JSON grafik atau peta kosong jika tipenya tidak sesuai.
Map<String, dynamic> _growthChartMap(dynamic value) =>
    value is Map<String, dynamic> ? value : const {};

/// Memilih item berbentuk objek JSON dari daftar payload grafik.
List<Map<String, dynamic>> _growthChartMaps(dynamic value) => value is List
    ? value.whereType<Map<String, dynamic>>().toList(growable: false)
    : const [];

/// Mengubah nilai respons menjadi teks dengan nilai pengganti opsional.
String _growthChartString(dynamic value, {String fallback = ''}) =>
    value?.toString() ?? fallback;

/// Mengubah nilai respons menjadi angka desimal atau nilai pengganti.
double _growthChartNumber(dynamic value, [double fallback = 0]) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? fallback;
