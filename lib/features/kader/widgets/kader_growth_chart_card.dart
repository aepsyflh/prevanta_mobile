import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';

class KaderGrowthChartCard extends StatelessWidget {
  final String activeChartKey;
  final ValueChanged<String> onChartTabChanged;
  final Map<String, GrowthChartModel> charts;

  const KaderGrowthChartCard({
    super.key,
    required this.activeChartKey,
    required this.onChartTabChanged,
    required this.charts,
  });

  @override
  Widget build(BuildContext context) {
    final chartKeys = [
      'tb-u',
      'bb-u',
      'bb-tb',
    ].where(charts.containsKey).toList(growable: false);
    final activeKey = charts.containsKey(activeChartKey)
        ? activeChartKey
        : chartKeys.isEmpty
        ? null
        : chartKeys.first;
    final chart = activeKey == null ? null : charts[activeKey];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grafik Pertumbuhan Balita (KMS Digital)',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Bandingkan tren tinggi, berat, dan proporsi tubuh berdasarkan data pengukuran yang tersimpan.',
            style: TextStyle(
              color: AppColors.textBody,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          if (chartKeys.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildMetricTabs(chartKeys, activeKey),
          ],
          const SizedBox(height: 14),
          if (chart == null)
            const _EmptyGrowthCharts()
          else ...[
            if (chart.hasWhoCurves)
              _WhoChartHeader(chart: chart)
            else
              Text(
                chart.description,
                style: const TextStyle(
                  color: AppColors.textBody,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            const SizedBox(height: 10),
            Container(
              height: 236,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDDD4CC)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A1E140A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _WebGrowthChartPainter(chart),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 12),
            _GrowthChartLegends(legends: chart.legends),
            if (chart.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '* ${chart.note}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTabs(List<String> chartKeys, String? activeKey) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2EFEB),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: chartKeys
            .map((key) {
              final chart = charts[key]!;
              final isActive = key == activeKey;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isActive,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onChartTabChanged(key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primaryDark : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: isActive
                            ? const [
                                BoxShadow(
                                  color: Color(0x337C2740),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        children: [
                          Text(
                            chart.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isActive
                                  ? Colors.white
                                  : AppColors.textBody,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '(${chart.subLabel})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isActive
                                  ? Colors.white
                                  : AppColors.textBody,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

class _WhoChartHeader extends StatelessWidget {
  final GrowthChartModel chart;

  const _WhoChartHeader({required this.chart});

  @override
  Widget build(BuildContext context) {
    final isGirl = chart.gender.toUpperCase() == 'P';
    final accent = isGirl ? const Color(0xFFB83265) : const Color(0xFF0B69A3);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isGirl
              ? const [Color(0xFFFDF0F4), Color(0xFFFAE3EB)]
              : const [Color(0xFFEBF4FB), Color(0xFFD8ECF8)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isGirl ? const Color(0xFFF2C6D7) : const Color(0xFFB8D9F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chart.standardTag.toUpperCase(),
                  style: TextStyle(
                    color: isGirl
                        ? const Color(0xFF8C4260)
                        : const Color(0xFF486581),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  chart.chartTitle,
                  style: TextStyle(
                    color: isGirl
                        ? const Color(0xFF491224)
                        : const Color(0xFF102A43),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: accent.withValues(alpha: 0.22), blurRadius: 6),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isGirl ? Icons.female : Icons.male,
                  color: Colors.white,
                  size: 13,
                ),
                const SizedBox(width: 4),
                Text(
                  chart.genderLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GrowthChartLegends extends StatelessWidget {
  final List<GrowthChartLegend> legends;

  const _GrowthChartLegends({required this.legends});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: legends
              .map(
                (legend) => SizedBox(
                  width: itemWidth,
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _legendColor(legend.tone),
                          shape: BoxShape.circle,
                          border: legend.tone == 'line'
                              ? Border.all(
                                  color: const Color(0xFF91455A),
                                  width: 2,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          legend.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textBody,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }

  Color _legendColor(String tone) => switch (tone) {
    'line' => Colors.white,
    'normal' => const Color(0xFFDFF1E5),
    'warning' => const Color(0xFFF5D965),
    'danger' => const Color(0xFFDF6F84),
    'obese' => const Color(0xFFE9A2AA),
    'recorded' => const Color(0xFF92C8A4),
    _ => const Color(0xFFB5ABA2),
  };
}

class _EmptyGrowthCharts extends StatelessWidget {
  const _EmptyGrowthCharts();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Text(
        'Grafik pertumbuhan belum tersedia.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
    ),
  );
}

class _WebGrowthChartPainter extends CustomPainter {
  final GrowthChartModel chart;

  const _WebGrowthChartPainter(this.chart);

  Rect _chartRect(Size size) =>
      Rect.fromLTRB(42, 14, size.width - 20, size.height - 42);

  Offset _project(GrowthChartCoordinate point, Rect plot) {
    final bounds = chart.bounds;
    final horizontalRatio =
        (point.x - bounds.left) / (bounds.right - bounds.left);
    final verticalRatio = (point.y - bounds.top) / (bounds.bottom - bounds.top);

    return Offset(
      plot.left + horizontalRatio * plot.width,
      plot.top + verticalRatio * plot.height,
    );
  }

  Path _pathFor(List<GrowthChartCoordinate> points, Rect plot) {
    final path = Path();
    if (points.isEmpty) return path;

    path.moveTo(
      _project(points.first, plot).dx,
      _project(points.first, plot).dy,
    );
    for (final point in points.skip(1)) {
      final projected = _project(point, plot);
      path.lineTo(projected.dx, projected.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final chartArea = _chartRect(size);
    canvas.drawRect(chartArea, Paint()..color = Colors.white);

    for (final zone in chart.curvedZones) {
      if (zone.points.length < 3) continue;
      final path = _pathFor(zone.points, chartArea)..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = _zoneColor(zone.type)
          ..style = PaintingStyle.fill,
      );
    }

    canvas.save();
    canvas.clipRect(chartArea);
    _drawGrid(canvas, chartArea);
    _drawCurves(canvas, chartArea);
    _drawMeasurements(canvas, chartArea);
    canvas.restore();

    canvas.drawRect(
      chartArea,
      Paint()
        ..color = const Color(0xFF806F60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    _drawAxisLabels(canvas, size, chartArea);
    _drawCurveEndLabels(canvas, chartArea);
    _drawEmptyMessage(canvas, chartArea);
  }

  void _drawGrid(Canvas canvas, Rect plot) {
    if (chart.xMinorGrid.isNotEmpty) {
      for (final line in chart.xMinorGrid) {
        final x = _project(
          GrowthChartCoordinate(x: line.position, y: chart.bounds.top),
          plot,
        ).dx;
        final color = line.isYear
            ? const Color(0xFFB5A494)
            : line.isStep
            ? const Color(0xFFDED4C8)
            : const Color(0xFFF1EAE2);
        final width = line.isYear
            ? 1.2
            : line.isStep
            ? 0.9
            : 0.6;
        canvas.drawLine(
          Offset(x, plot.top),
          Offset(x, plot.bottom),
          Paint()
            ..color = color
            ..strokeWidth = width,
        );
      }
    } else {
      for (final tick in chart.xTicks) {
        final x = _project(
          GrowthChartCoordinate(x: tick.position, y: chart.bounds.top),
          plot,
        ).dx;
        canvas.drawLine(
          Offset(x, plot.top),
          Offset(x, plot.bottom),
          Paint()
            ..color = const Color(0xFFEEE7DF)
            ..strokeWidth = 0.8,
        );
      }
    }

    if (chart.yMinorGrid.isNotEmpty) {
      for (final line in chart.yMinorGrid) {
        final y = _project(
          GrowthChartCoordinate(x: chart.bounds.left, y: line.position),
          plot,
        ).dy;
        final isTen = line.value % 10 == 0;
        final color = isTen
            ? const Color(0xFFC8B9A9)
            : line.isMajor
            ? const Color(0xFFE0D5C8)
            : const Color(0xFFF1EAE2);
        final width = isTen
            ? 1.1
            : line.isMajor
            ? 0.8
            : 0.55;
        canvas.drawLine(
          Offset(plot.left, y),
          Offset(plot.right, y),
          Paint()
            ..color = color
            ..strokeWidth = width,
        );
      }
    } else {
      for (final tick in chart.yTicks) {
        final y = _project(
          GrowthChartCoordinate(x: chart.bounds.left, y: tick.position),
          plot,
        ).dy;
        canvas.drawLine(
          Offset(plot.left, y),
          Offset(plot.right, y),
          Paint()
            ..color = const Color(0xFFEEE7DF)
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  void _drawCurves(Canvas canvas, Rect plot) {
    for (final curve in chart.whoCurves) {
      if (curve.points.length < 2) continue;
      canvas.drawPath(
        _pathFor(curve.points, plot),
        Paint()
          ..color = _curveColor(curve.tone)
          ..style = PaintingStyle.stroke
          ..strokeWidth = curve.tone == 'median' ? 2.1 : 1.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _drawMeasurements(Canvas canvas, Rect plot) {
    if (chart.points.length > 1) {
      canvas.drawPath(
        _pathFor(chart.points, plot),
        Paint()
          ..color = const Color(0xFF1B2A4A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final point in chart.points) {
      final offset = _project(point, plot);
      canvas.drawCircle(offset, 4.6, Paint()..color = Colors.white);
      canvas.drawCircle(
        offset,
        3.3,
        Paint()
          ..color = const Color(0xFF1B2A4A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawAxisLabels(Canvas canvas, Size size, Rect plot) {
    for (final tick in chart.yTicks) {
      _paintText(
        canvas,
        tick.label,
        Offset(
          plot.left - 5,
          _project(
            GrowthChartCoordinate(x: chart.bounds.left, y: tick.position),
            plot,
          ).dy,
        ),
        fontSize: 8.4,
        color: const Color(0xFF483D34),
        weight: FontWeight.w700,
        align: TextAlign.right,
      );
    }

    for (final tick in chart.xTicks) {
      var label = tick.label;
      if (size.width < 500) {
        label = label.replaceAll(RegExp(r' thn \(\d+\)'), ' thn');
      }
      _paintText(
        canvas,
        label,
        Offset(
          _project(
            GrowthChartCoordinate(x: tick.position, y: chart.bounds.bottom),
            plot,
          ).dx,
          plot.bottom + 10,
        ),
        fontSize: chart.xTicks.length > 8 ? 7.4 : 8.2,
        color: const Color(0xFF3B3026),
        weight: FontWeight.w700,
        align: TextAlign.center,
      );
    }

    if (chart.xAxisTitle.isNotEmpty) {
      _paintText(
        canvas,
        chart.xAxisTitle,
        Offset(plot.center.dx, size.height - 2),
        fontSize: 9,
        color: const Color(0xFF2C2118),
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
    }

    if (chart.yAxisTitle.isNotEmpty) {
      canvas.save();
      canvas.translate(11, plot.center.dy);
      canvas.rotate(-math.pi / 2);
      _paintText(
        canvas,
        chart.yAxisTitle,
        Offset.zero,
        fontSize: 9,
        color: const Color(0xFF2C2118),
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
      canvas.restore();
    }
  }

  void _drawCurveEndLabels(Canvas canvas, Rect plot) {
    for (final curve in chart.whoCurves) {
      _paintText(
        canvas,
        curve.shortLabel,
        Offset(plot.right + 6, _project(curve.end, plot).dy),
        fontSize: 9,
        color: _curveColor(curve.tone),
        weight: FontWeight.w800,
        align: TextAlign.left,
      );
    }
  }

  void _drawEmptyMessage(Canvas canvas, Rect plot) {
    if (chart.points.isNotEmpty || chart.emptyTitle.isEmpty) return;
    final box = Rect.fromCenter(
      center: plot.center,
      width: math.min(plot.width - 16, 280).toDouble(),
      height: 56,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()..color = const Color(0xEFFFFFFF),
    );
    _paintText(
      canvas,
      chart.emptyTitle,
      Offset(box.center.dx, box.center.dy - 7),
      fontSize: 11,
      color: AppColors.textDark,
      weight: FontWeight.w800,
      align: TextAlign.center,
    );
    _paintText(
      canvas,
      chart.emptyCopy,
      Offset(box.center.dx, box.center.dy + 10),
      fontSize: 8.5,
      color: AppColors.textBody,
      weight: FontWeight.w600,
      align: TextAlign.center,
      maxWidth: box.width - 14,
    );
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset anchor, {
    required double fontSize,
    required Color color,
    required FontWeight weight,
    required TextAlign align,
    double maxWidth = 240,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    final left = switch (align) {
      TextAlign.left || TextAlign.start => anchor.dx,
      TextAlign.right || TextAlign.end => anchor.dx - painter.width,
      _ => anchor.dx - painter.width / 2,
    };
    painter.paint(canvas, Offset(left, anchor.dy - painter.height / 2));
  }

  Color _zoneColor(String tone) => switch (tone) {
    'normal' => const Color(0xFFEAF6EE),
    'warning' => const Color(0xFFFFF6E7),
    'danger' => const Color(0xFFFFF0F3),
    'overweight' => const Color(0xFFFFF4DF),
    'obese' => const Color(0xFFFFE8E8),
    _ => Colors.transparent,
  };

  Color _curveColor(String tone) => switch (tone) {
    'neutral' => const Color(0xFF333333),
    'green' => const Color(0xFFD9383A),
    'median' => const Color(0xFF008542),
    'amber' => const Color(0xFFD9383A),
    'red' => const Color(0xFF111111),
    _ => const Color(0xFF806F60),
  };

  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
    final plot = _chartRect(size);

    return chart.points
        .map((point) {
          final position = _project(point, plot);
          return CustomPainterSemantics(
            rect: Rect.fromCircle(center: position, radius: 12),
            properties: SemanticsProperties(
              label: point.tooltip.isEmpty ? chart.label : point.tooltip,
            ),
          );
        })
        .toList(growable: false);
  };

  @override
  bool shouldRepaint(covariant _WebGrowthChartPainter oldDelegate) =>
      oldDelegate.chart != chart;
}
