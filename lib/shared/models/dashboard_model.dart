class AgeGroupStat {
  final int total;
  final int normal;
  final int pendek;
  final int sangat;

  AgeGroupStat({
    required this.total,
    required this.normal,
    required this.pendek,
    required this.sangat,
  });

  factory AgeGroupStat.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AgeGroupStat(total: 0, normal: 0, pendek: 0, sangat: 0);
    }
    return AgeGroupStat(
      total: _asInt(json['total']),
      normal: _asInt(json['normal']),
      pendek: _asInt(json['pendek']),
      sangat: _asInt(json['sangat']),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class DashboardDataModel {
  final int totalBalita;
  final int hadirDitimbang;
  final int giziNormal;
  final int pendek;
  final int sangatPendek;
  final int giziKurang;
  final double prevalensi;
  final int stuntingCount;
  final int totalDiukur;
  final List<String> trenLabels;
  final List<double> trenValues;
  final AgeGroupStat stat023;
  final AgeGroupStat stat2459;
  final int totalDiukurHariIni;

  DashboardDataModel({
    required this.totalBalita,
    required this.hadirDitimbang,
    required this.giziNormal,
    required this.pendek,
    required this.sangatPendek,
    required this.giziKurang,
    required this.prevalensi,
    required this.stuntingCount,
    required this.totalDiukur,
    required this.trenLabels,
    required this.trenValues,
    required this.stat023,
    required this.stat2459,
    required this.totalDiukurHariIni,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic>? rawLabels = json['tren_labels'] as List<dynamic>?;
    final List<dynamic>? rawValues = json['tren_values'] as List<dynamic>?;

    final List<String> parsedLabels = rawLabels != null
        ? rawLabels.map((e) => e.toString()).toList()
        : [];

    final List<double> parsedValues = rawValues != null
        ? rawValues.map((e) => _asDouble(e)).toList()
        : [];

    return DashboardDataModel(
      totalBalita: _asInt(json['total_balita']),
      hadirDitimbang: _asInt(json['hadir_ditimbang']),
      giziNormal: _asInt(json['gizi_normal']),
      pendek: _asInt(json['pendek']),
      sangatPendek: _asInt(json['sangat_pendek']),
      giziKurang: _asInt(json['gizi_kurang']),
      prevalensi: _asDouble(json['prevalensi']),
      stuntingCount: _asInt(json['stunting_count']),
      totalDiukur: _asInt(json['total_diukur']),
      trenLabels: parsedLabels,
      trenValues: parsedValues,
      stat023: AgeGroupStat.fromJson(json['stat_023'] as Map<String, dynamic>?),
      stat2459: AgeGroupStat.fromJson(json['stat_2459'] as Map<String, dynamic>?),
      totalDiukurHariIni: _asInt(json['total_diukur_hari_ini']),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

