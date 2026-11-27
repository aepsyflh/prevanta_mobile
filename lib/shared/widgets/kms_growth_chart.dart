import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/shared/models/kms_chart_point_model.dart';

class KmsGrowthChartCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final List<KmsChartPointModel> currentPoints =
        charts[activeChartKey] ?? const [];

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

          // Kotak Kanvas Grafik WHO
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
                : CustomPaint(
                    painter: _KmsWhoChartPainter(
                      points: currentPoints,
                      showWhoZones: activeChartKey == 'tb-u',
                    ),
                  ),
          ),
          const SizedBox(height: 14),

          // Legenda 2x2 sesuai Figma
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  isLinePill: true,
                  color: const Color(0xFF881337),
                  label: 'Pertumbuhan $namaPanggilan',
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

  Widget _buildChartTab({
    required String chartKey,
    required String title,
    required String subtitle,
  }) {
    final bool isActive = activeChartKey == chartKey;
    return GestureDetector(
      onTap: () => onChartTabChanged(chartKey),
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
        Container(
          width: isLinePill ? 14 : 11,
          height: isLinePill ? 6 : 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(isLinePill ? 4 : 3),
            border: borderColor != null ? Border.all(color: borderColor) : null,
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

  const _KmsWhoChartPainter({required this.points, required this.showWhoZones});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double leftPad = 42.0;
    const double rightPad = 14.0;
    const double topPad = 14.0;
    const double bottomPad = 28.0;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;

    // Batas sumbu Y: untuk TB/U gunakan rentang Z-Score WHO (-4 s/d +3 SD) seperti di BalitaKmsController.php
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

      // Zona Hijau Normal (+2 SD s/d -2 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yPlus2, leftPad + chartW, yMinus2),
        Paint()..color = const Color(0xFFD1FAE5).withValues(alpha: 0.55),
      );
      // Zona Kuning Pendek (-2 SD s/d -3 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus2, leftPad + chartW, yMinus3),
        Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.70),
      );
      // Zona Merah Sangat Pendek (-3 SD s/d -4 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus3, leftPad + chartW, yMinus4),
        Paint()..color = const Color(0xFFFFE4E6).withValues(alpha: 0.75),
      );

      // Garis threshold (+2 SD, 0 Med, -2 SD, -3 SD)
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
      // Grid sumbu Y standar untuk BB/U dan BB/TB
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

    // 2. Hitung posisi koordinat tiap titik pemeriksaan
    final List<Offset> offsets = [];
    final int n = points.length;
    for (int i = 0; i < n; i++) {
      final double x = n > 1
          ? leftPad + (i / (n - 1)) * chartW
          : leftPad + chartW / 2;
      final double y = valueToY(points[i].y);
      offsets.add(Offset(x, y));

      // Garis grid vertikal tipis & label sumbu X
      canvas.drawLine(
        Offset(x, topPad),
        Offset(x, topPad + chartH),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.05)
          ..strokeWidth = 1,
      );

      final bool isLast = i == n - 1;
      final xTp = TextPainter(
        text: TextSpan(
          text: points[i].labelX,
          style: TextStyle(
            color: isLast ? const Color(0xFFE11D48) : AppColors.textMuted,
            fontSize: 8.5,
            fontWeight: isLast ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xTp.paint(canvas, Offset(x - xTp.width / 2, topPad + chartH + 8));
    }

    // 3. Gambar Garis Kurva Pertumbuhan Anak
    if (offsets.length > 1) {
      final Path path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF881337)
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 4. Gambar Bulatan Titik & Kotak Callout pada Titik Terakhir
    for (int i = 0; i < offsets.length; i++) {
      final Offset pt = offsets[i];
      final bool isLast = i == offsets.length - 1;

      canvas.drawCircle(pt, isLast ? 4.8 : 3.8, Paint()..color = Colors.white);
      canvas.drawCircle(
        pt,
        isLast ? 3.6 : 2.6,
        Paint()
          ..color = isLast ? const Color(0xFFE11D48) : const Color(0xFF881337),
      );

      if (isLast && points[i].calloutTitle.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${points[i].calloutTitle}\n',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: points[i].calloutSub,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
        )..layout();

        final double boxW = tp.width + 14;
        final double boxH = tp.height + 8;
        final double boxLeft = (pt.dx - boxW - 8).clamp(
          leftPad + 2,
          leftPad + chartW - boxW,
        );
        final double boxTop = (pt.dy - boxH / 2).clamp(
          topPad + 2,
          topPad + chartH - boxH - 2,
        );

        final RRect rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(boxLeft, boxTop, boxW, boxH),
          const Radius.circular(6),
        );
        canvas.drawRRect(rrect, Paint()..color = const Color(0xFF6B1D36));
        tp.paint(canvas, Offset(boxLeft + 7, boxTop + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KmsWhoChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.showWhoZones != showWhoZones;
  }
}
