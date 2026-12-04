import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_growth_chart_card.dart';
import 'package:prevanta_mobile/shared/models/kms_chart_point_model.dart';

const Color _kFallbackChildNavy = Color(0xFF1B2A4A);
const Color _kFallbackLatestNavy = Color(0xFF0F294A);
const Color _kFallbackActiveMaroon = Color(0xFF8F2845);
const Color _kFallbackTooltipBg = Color(0xF5142038);
const Color _kFallbackBadgeBg = Color(0xEBB43A5A);

class KmsGrowthChartCard extends StatefulWidget {
  final String namaPanggilan;
  final String activeChartKey; // 'tb-u' | 'bb-u' | 'bb-tb'
  final ValueChanged<String> onChartTabChanged;
  final Map<String, List<KmsChartPointModel>> charts;

  const KmsGrowthChartCard({
    super.key,
    required this.namaPanggilan,
    required this.activeChartKey,
    required this.onChartTabChanged,
    required this.charts,
  });

  @override
  State<KmsGrowthChartCard> createState() => _KmsGrowthChartCardState();
}

class _KmsGrowthChartCardState extends State<KmsGrowthChartCard> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant KmsGrowthChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeChartKey != widget.activeChartKey ||
        oldWidget.charts != widget.charts) {
      _selectedIndex = null;
    }
  }

  List<Offset> _computeOffsets(
    List<KmsChartPointModel> points,
    Size size,
    bool showWhoZones,
  ) {
    if (points.isEmpty) return const [];

    const double leftPad = 42.0;
    const double rightPad = 14.0;
    const double topPad = 14.0;
    const double bottomPad = 28.0;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;

    double minY = -4.0;
    double maxY = 3.0;

    if (!showWhoZones) {
      final ys = points.map((p) => p.y);
      final minVal = ys.reduce((a, b) => a < b ? a : b);
      final maxVal = ys.reduce((a, b) => a > b ? a : b);
      minY = (minVal - 2.0).floorToDouble();
      maxY = (maxVal + 2.0).ceilToDouble();
      if (maxY == minY) maxY = minY + 5.0;
    }

    double valueToY(double val) {
      final clamped = val.clamp(minY, maxY);
      final ratio = (clamped - minY) / (maxY - minY);
      return topPad + (1.0 - ratio) * chartH;
    }

    final int n = points.length;
    return List<Offset>.generate(n, (i) {
      final double x = n > 1
          ? leftPad + (i / (n - 1)) * chartW
          : leftPad + chartW / 2;
      final double y = valueToY(points[i].y);
      return Offset(x, y);
    }, growable: false);
  }

  void _handleTap(
    TapUpDetails details,
    Size size,
    List<KmsChartPointModel> points,
    bool showWhoZones,
  ) {
    final offsets = _computeOffsets(points, size, showWhoZones);
    final hitIndex = findNearestKmsPointIndex(
      details.localPosition,
      offsets,
      maxHitRadius: 24.0,
    );

    setState(() {
      if (hitIndex == null || hitIndex == _selectedIndex) {
        _selectedIndex = null;
      } else {
        _selectedIndex = hitIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<KmsChartPointModel> currentPoints =
        widget.charts[widget.activeChartKey] ?? const [];
    final bool showWhoZones = widget.activeChartKey == 'tb-u';
    final int? validSelected =
        _selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < currentPoints.length
        ? _selectedIndex
        : null;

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
          // Judul Grafik
          const Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Grafik Pertumbuhan (KMS Digital)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(
            'Standar Baku Antropometri WHO & Kemenkes RI',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),

          // 3 Tab Indikator: TB/U | BB/U | BB/TB
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3F4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'tb-u',
                    title: 'TB/U',
                    subtitle: '(Tinggi/U)',
                  ),
                ),
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'bb-u',
                    title: 'BB/U',
                    subtitle: '(Berat/U)',
                  ),
                ),
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'bb-tb',
                    title: 'BB/TB',
                    subtitle: '(Gizi)',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kotak Kanvas Grafik WHO (Interaktif Tap-to-Inspect)
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: currentPoints.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada data titik pengukuran untuk grafik ini.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final offsets = _computeOffsets(
                        currentPoints,
                        size,
                        showWhoZones,
                      );
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (details) => _handleTap(
                                details,
                                size,
                                currentPoints,
                                showWhoZones,
                              ),
                              child: CustomPaint(
                                painter: _KmsWhoChartPainter(
                                  points: currentPoints,
                                  showWhoZones: showWhoZones,
                                  selectedIndex: validSelected,
                                ),
                              ),
                            ),
                          ),
                          if (validSelected != null)
                            _buildTooltip(
                              size: size,
                              anchor: offsets[validSelected],
                              point: currentPoints[validSelected],
                              isLatest:
                                  validSelected == currentPoints.length - 1,
                            ),
                        ],
                      );
                    },
                  ),
          ),
          const SizedBox(height: 14),

          // Legenda 2x2 selaras palet plot Navy
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  isLinePill: true,
                  color: _kFallbackChildNavy,
                  label: 'Pertumbuhan ${widget.namaPanggilan}',
                  isBold: true,
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFD1FAE5),
                  borderColor: const Color(0xFF34D399),
                  label: 'Normal (-2 sd +2 SD)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFFEF3C7),
                  borderColor: const Color(0xFFFBBF24),
                  label: 'Pendek (-3 sd -2 SD)',
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFFFE4E6),
                  borderColor: const Color(0xFFF87171),
                  label: 'Sangat Pendek (< -3 SD)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTooltip({
    required Size size,
    required Offset anchor,
    required KmsChartPointModel point,
    required bool isLatest,
  }) {
    final String summary = [
      if (point.labelX.isNotEmpty) point.labelX,
      if (point.calloutTitle.isNotEmpty) point.calloutTitle,
      if (point.calloutSub.isNotEmpty) point.calloutSub,
    ].join(' • ');

    final double maxW = math.min(220.0, math.max(130.0, size.width - 8));
    const double estH = 62.0;
    final double left = (anchor.dx - maxW / 2).clamp(
      2.0,
      math.max(2.0, size.width - maxW - 2.0),
    );
    final bool showBelow = anchor.dy < estH + 14;
    final double top = showBelow
        ? (anchor.dy + 12).clamp(2.0, math.max(2.0, size.height - estH - 2.0))
        : (anchor.dy - estH - 10).clamp(
            2.0,
            math.max(2.0, size.height - estH - 2.0),
          );

    return Positioned(
      left: left,
      top: top,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Container(
          key: const ValueKey('kms_fallback_tooltip'),
          padding: const EdgeInsets.fromLTRB(9, 6, 7, 7),
          decoration: BoxDecoration(
            color: _kFallbackTooltipBg,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLatest) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _kFallbackBadgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Terbaru',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                    ],
                    Text(
                      summary.isNotEmpty
                          ? summary
                          : point.y.toStringAsFixed(1),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = null),
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartTab({
    required String chartKey,
    required String title,
    required String subtitle,
  }) {
    final bool isActive = widget.activeChartKey == chartKey;
    return GestureDetector(
      onTap: () => widget.onChartTabChanged(chartKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFB83B5E) : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isActive ? Colors.white : AppColors.textDark,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 9.5,
                color: isActive ? Colors.white70 : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    Color? borderColor,
    required String label,
    bool isLinePill = false,
    bool isBold = false,
  }) {
    return Row(
      children: [
        if (isLinePill)
          SizedBox(
            width: 16,
            height: 10,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 16,
                  height: 2,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.1),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
              border: borderColor != null
                  ? Border.all(color: borderColor)
                  : null,
            ),
          ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              color: isBold ? AppColors.textDark : AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _KmsWhoChartPainter extends CustomPainter {
  final List<KmsChartPointModel> points;
  final bool showWhoZones;
  final int? selectedIndex;

  const _KmsWhoChartPainter({
    required this.points,
    required this.showWhoZones,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double leftPad = 42.0;
    const double rightPad = 14.0;
    const double topPad = 14.0;
    const double bottomPad = 28.0;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;

    double minY = -4.0;
    double maxY = 3.0;

    if (!showWhoZones) {
      final ys = points.map((p) => p.y);
      final minVal = ys.reduce((a, b) => a < b ? a : b);
      final maxVal = ys.reduce((a, b) => a > b ? a : b);
      minY = (minVal - 2.0).floorToDouble();
      maxY = (maxVal + 2.0).ceilToDouble();
      if (maxY == minY) maxY = minY + 5.0;
    }

    double valueToY(double val) {
      final clamped = val.clamp(minY, maxY);
      final ratio = (clamped - minY) / (maxY - minY);
      return topPad + (1.0 - ratio) * chartH;
    }

    // 1. Gambar Zona Warna WHO jika tab TB/U aktif
    if (showWhoZones) {
      final double yPlus2 = valueToY(2.0);
      final double yMinus2 = valueToY(-2.0);
      final double yMinus3 = valueToY(-3.0);
      final double yMinus4 = valueToY(-4.0);

      canvas.drawRect(
        Rect.fromLTRB(leftPad, yPlus2, leftPad + chartW, yMinus2),
        Paint()..color = const Color(0xFFD1FAE5).withValues(alpha: 0.55),
      );
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus2, leftPad + chartW, yMinus3),
        Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.70),
      );
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus3, leftPad + chartW, yMinus4),
        Paint()..color = const Color(0xFFFFE4E6).withValues(alpha: 0.75),
      );

      final thresholds = <Map<String, dynamic>>[
        {
          'val': 2.0,
          'label': '+2 SD',
          'color': const Color(0xFF059669),
          'solid': false,
        },
        {
          'val': 0.0,
          'label': '0 (Med)',
          'color': const Color(0xFF10B981),
          'solid': true,
        },
        {
          'val': -2.0,
          'label': '-2 SD',
          'color': const Color(0xFFD97706),
          'solid': false,
        },
        {
          'val': -3.0,
          'label': '-3 SD',
          'color': const Color(0xFFE11D48),
          'solid': false,
        },
      ];

      for (final t in thresholds) {
        final double y = valueToY(t['val'] as double);
        final Color c = t['color'] as Color;
        final bool solid = t['solid'] as bool;
        final Paint linePaint = Paint()
          ..color = c.withValues(alpha: solid ? 0.85 : 0.65)
          ..strokeWidth = solid ? 1.5 : 1.0;

        if (solid) {
          canvas.drawLine(
            Offset(leftPad, y),
            Offset(leftPad + chartW, y),
            linePaint,
          );
        } else {
          double startX = leftPad;
          while (startX < leftPad + chartW) {
            canvas.drawLine(
              Offset(startX, y),
              Offset((startX + 4).clamp(leftPad, leftPad + chartW), y),
              linePaint,
            );
            startX += 7;
          }
        }

        final tp = TextPainter(
          text: TextSpan(
            text: t['label'] as String,
            style: TextStyle(
              color: c,
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(2, y - tp.height / 2));
      }
    } else {
      for (int i = 0; i <= 3; i++) {
        final double val = minY + ((maxY - minY) / 3) * i;
        final double y = valueToY(val);
        canvas.drawLine(
          Offset(leftPad, y),
          Offset(leftPad + chartW, y),
          Paint()..color = AppColors.borderSoft,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: val.toStringAsFixed(0),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
      }
    }

    // 2. Hitung posisi koordinat tiap titik & thinning label sumbu X agar tidak bertumpuk
    final List<Offset> offsets = [];
    final int n = points.length;
    final int labelStep = math.max(1, (n / 6).ceil());
    double? lastLabelX;

    for (int i = 0; i < n; i++) {
      final double x = n > 1
          ? leftPad + (i / (n - 1)) * chartW
          : leftPad + chartW / 2;
      final double y = valueToY(points[i].y);
      offsets.add(Offset(x, y));

      final bool isLast = i == n - 1;
      final bool shouldDrawTick = i == 0 || isLast || i % labelStep == 0;
      if (shouldDrawTick) {
        canvas.drawLine(
          Offset(x, topPad),
          Offset(x, topPad + chartH),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.05)
            ..strokeWidth = 1,
        );

        if (lastLabelX == null || (x - lastLabelX).abs() >= 34.0) {
          final xTp = TextPainter(
            text: TextSpan(
              text: points[i].labelX,
              style: TextStyle(
                color: isLast ? _kFallbackLatestNavy : AppColors.textMuted,
                fontSize: 8.5,
                fontWeight: isLast ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          xTp.paint(canvas, Offset(x - xTp.width / 2, topPad + chartH + 8));
          lastLabelX = x;
        }
      }
    }

    final metrics = KmsPointVisualMetrics.fromProjectedPoints(
      offsets,
      isFullscreen: false,
    );
    final int latestIndex = offsets.length - 1;
    final visibleIndices = resolveVisibleKmsMarkerIndices(
      offsets,
      latestIndex: latestIndex,
      selectedIndex: selectedIndex,
      metrics: metrics,
    );

    // 3. Gambar Garis Kurva Pertumbuhan Anak (Solid Navy adaptif)
    if (offsets.length > 1) {
      final Path path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _kFallbackChildNavy
          ..strokeWidth = metrics.lineWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 4. Gambar Titik Adaptif (Solid Navy + Halo Putih + Latest Halo + Active Maroon)
    final whiteHaloPaint = Paint()..color = Colors.white;
    final coreNavyPaint = Paint()..color = _kFallbackChildNavy;

    for (final index in visibleIndices) {
      if (index == latestIndex || index == selectedIndex) continue;
      final pt = offsets[index];
      canvas.drawCircle(
        pt,
        metrics.pointRadius + metrics.haloWidth,
        whiteHaloPaint,
      );
      canvas.drawCircle(pt, metrics.pointRadius, coreNavyPaint);
    }

    if (latestIndex >= 0 && latestIndex != selectedIndex) {
      final pt = offsets[latestIndex];
      final outerRadius = metrics.latestPointRadius + 2.4;
      canvas.drawCircle(pt, outerRadius, Paint()..color = const Color(0x291B2A4A));
      canvas.drawCircle(
        pt,
        outerRadius,
        Paint()
          ..color = const Color(0x591B2A4A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
      canvas.drawCircle(
        pt,
        metrics.latestPointRadius + metrics.latestHaloWidth,
        whiteHaloPaint,
      );
      canvas.drawCircle(
        pt,
        metrics.latestPointRadius,
        Paint()..color = _kFallbackLatestNavy,
      );
    }

    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < offsets.length) {
      final pt = offsets[selectedIndex!];
      final outerRadius = metrics.activePointRadius + 2.6;
      canvas.drawCircle(pt, outerRadius, Paint()..color = const Color(0x2E8F2845));
      canvas.drawCircle(
        pt,
        outerRadius,
        Paint()
          ..color = const Color(0x738F2845)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.drawCircle(
        pt,
        metrics.activePointRadius + 1.3,
        whiteHaloPaint,
      );
      canvas.drawCircle(
        pt,
        metrics.activePointRadius,
        Paint()..color = _kFallbackActiveMaroon,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KmsWhoChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.showWhoZones != showWhoZones ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
