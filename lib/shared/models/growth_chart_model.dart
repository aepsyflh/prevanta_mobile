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
  });

  bool get hasWhoCurves => whoCurves.isNotEmpty;

  factory GrowthChartModel.fromJson(String key, Map<String, dynamic> json) {
    final bounds = _growthChartMap(json['chartBounds']);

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
      points: _growthChartMaps(json['points'])
          .map(GrowthChartCoordinate.fromJson)
          .toList(growable: false),
      xTicks: _growthChartMaps(json['xTicks'])
          .map((tick) => GrowthChartAxisTick.fromJson(tick, 'x'))
          .toList(growable: false),
      yTicks: _growthChartMaps(json['yTicks'])
          .map((tick) => GrowthChartAxisTick.fromJson(tick, 'y'))
          .toList(growable: false),
      xMinorGrid: _growthChartMaps(json['xMinorGrid'])
          .map((line) => GrowthChartGridline.fromJson(line, 'x'))
          .toList(growable: false),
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
    );
  }
}

class GrowthChartBounds {
  final double left;
  final double right;
  final double top;
  final double bottom;

  const GrowthChartBounds({
    this.left = 68,
    this.right = 860,
    this.top = 28,
    this.bottom = 318,
  });

  factory GrowthChartBounds.fromJson(Map<String, dynamic> json) =>
      GrowthChartBounds(
        left: _growthChartNumber(json['left'], 68),
        right: _growthChartNumber(json['right'], 860),
        top: _growthChartNumber(json['top'], 28),
        bottom: _growthChartNumber(json['bottom'], 318),
      );
}

class GrowthChartCoordinate {
  final double x;
  final double y;
  final String tooltip;

  const GrowthChartCoordinate({
    required this.x,
    required this.y,
    this.tooltip = '',
  });

  factory GrowthChartCoordinate.fromJson(Map<String, dynamic> json) =>
      GrowthChartCoordinate(
        x: _growthChartNumber(json['x']),
        y: _growthChartNumber(json['y']),
        tooltip: _growthChartString(json['tooltip']),
      );

  static List<GrowthChartCoordinate> fromPolyline(dynamic value) {
    if (value is! String || value.trim().isEmpty) return const [];

    return value
        .trim()
        .split(RegExp(r'\s+'))
        .map((pair) {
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

class GrowthChartAxisTick {
  final double position;
  final String label;
  final String tone;

  const GrowthChartAxisTick({
    required this.position,
    required this.label,
    this.tone = 'neutral',
  });

  factory GrowthChartAxisTick.fromJson(
    Map<String, dynamic> json,
    String axis,
  ) => GrowthChartAxisTick(
    position: _growthChartNumber(json[axis]),
    label: _growthChartString(json['label']),
    tone: _growthChartString(json['tone'], fallback: 'neutral'),
  );
}

class GrowthChartGridline {
  final double position;
  final bool isYear;
  final bool isStep;
  final bool isMajor;
  final int value;

  const GrowthChartGridline({
    required this.position,
    this.isYear = false,
    this.isStep = false,
    this.isMajor = false,
    this.value = 0,
  });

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

class GrowthChartZone {
  final String type;
  final List<GrowthChartCoordinate> points;

  const GrowthChartZone({required this.type, required this.points});

  factory GrowthChartZone.fromJson(Map<String, dynamic> json) =>
      GrowthChartZone(
        type: _growthChartString(json['type']),
        points: GrowthChartCoordinate.fromPolyline(json['points']),
      );
}

class GrowthChartCurve {
  final String label;
  final String shortLabel;
  final String tone;
  final List<GrowthChartCoordinate> points;
  final GrowthChartCoordinate end;

  const GrowthChartCurve({
    required this.label,
    required this.shortLabel,
    required this.tone,
    required this.points,
    required this.end,
  });

  factory GrowthChartCurve.fromJson(Map<String, dynamic> json) =>
      GrowthChartCurve(
        label: _growthChartString(json['label']),
        shortLabel: _growthChartString(json['short']),
        tone: _growthChartString(json['tone']),
        points: GrowthChartCoordinate.fromPolyline(json['points']),
        end: GrowthChartCoordinate.fromJson(_growthChartMap(json['end'])),
      );
}

class GrowthChartLegend {
  final String tone;
  final String label;

  const GrowthChartLegend({required this.tone, required this.label});

  factory GrowthChartLegend.fromJson(Map<String, dynamic> json) =>
      GrowthChartLegend(
        tone: _growthChartString(json['tone']),
        label: _growthChartString(json['label']),
      );
}

Map<String, dynamic> _growthChartMap(dynamic value) =>
    value is Map<String, dynamic> ? value : const {};

List<Map<String, dynamic>> _growthChartMaps(dynamic value) => value is List
    ? value.whereType<Map<String, dynamic>>().toList(growable: false)
    : const [];

String _growthChartString(dynamic value, {String fallback = ''}) =>
    value?.toString() ?? fallback;

double _growthChartNumber(dynamic value, [double fallback = 0]) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? fallback;
