class KmsChartPointModel {
  final double x;
  final double y;
  final String labelX;
  final String calloutTitle;
  final String calloutSub;

  const KmsChartPointModel({
    required this.x,
    required this.y,
    required this.labelX,
    required this.calloutTitle,
    required this.calloutSub,
  });

  factory KmsChartPointModel.fromJson(Map<String, dynamic> json) {
    return KmsChartPointModel(
      x: double.tryParse('${json['x'] ?? 0}') ?? 0.0,
      y: double.tryParse('${json['y'] ?? 0}') ?? 0.0,
      labelX: (json['label_x'] ?? '').toString(),
      calloutTitle: (json['callout_title'] ?? '').toString(),
      calloutSub: (json['callout_sub'] ?? '').toString(),
    );
  }
}
