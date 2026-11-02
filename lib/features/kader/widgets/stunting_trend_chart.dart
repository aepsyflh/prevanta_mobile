import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class StuntingTrendChart extends StatelessWidget {
  final List<String>? labels;
  final List<double>? values;
  final double? latestPrevalence;

  const StuntingTrendChart({
    super.key,
    this.labels,
    this.values,
    this.latestPrevalence,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> displayLabels = (labels != null && labels!.isNotEmpty)
        ? labels!
        : const ['Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt'];

    final List<double> displayValues = (values != null && values!.isNotEmpty)
        ? values!
        : const [26.5, 25.2, 24.1, 23.3, 22.4, 21.9];

    final double firstVal = displayValues.first;
    final double lastVal = latestPrevalence ?? displayValues.last;
    final bool isImproving = lastVal <= firstVal;

    final String periodText = displayLabels.length >= 2
        ? 'Periode ${displayLabels.first} – ${displayLabels.last}'
        : 'Periode 6 Bulan Terakhir';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Kategori, Judul, Subtitle
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'ANALISIS LONGITUDINAL',
                          style: AppTextStyles.captionSemiBold.copyWith(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tren Prevalensi Stunting',
                      style: AppTextStyles.h2.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      periodText,
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 11.5,
                        color: AppColors.textBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Banner Evaluasi 6 Bulan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isImproving ? Icons.check_rounded : Icons.info_outline_rounded,
                          size: 15,
                          color: isImproving ? AppColors.primary : AppColors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Evaluasi Kinerja ${displayValues.length} Bulan',
                          style: AppTextStyles.bodySemiBold.copyWith(
                            fontSize: 12,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isImproving ? AppColors.greenTint : AppColors.amberTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isImproving ? 'Tren Membaik' : 'Perlu Perhatian',
                        style: AppTextStyles.badge.copyWith(
                          fontSize: 10.5,
                          color: isImproving ? AppColors.greenDark : AppColors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.captionRegular.copyWith(
                      fontSize: 11.5,
                      color: AppColors.textBody,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: isImproving
                            ? 'Prevalensi stunting '
                            : 'Prevalensi stunting berubah dari ',
                      ),
                      TextSpan(
                        text: '${firstVal.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const TextSpan(text: ' ke '),
                      TextSpan(
                        text: '${lastVal.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      TextSpan(
                        text: isImproving
                            ? ' didukung intervensi pemantauan gizi.'
                            : ' evaluasi lebih lanjut disarankan.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Area Grafik
          LayoutBuilder(
            builder: (context, chartConstraints) {
              return SizedBox(
                height: 180,
                width: chartConstraints.maxWidth,
                child: CustomPaint(
                  painter: _StuntingPrevalenceChartPainter(
                    months: displayLabels,
                    values: displayValues,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StuntingPrevalenceChartPainter extends CustomPainter {
  final List<String> months;
  final List<double> values;

  const _StuntingPrevalenceChartPainter({
    required this.months,
    required this.values,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const double leftPadding = 30.0;
    const double rightPadding = 16.0;
    const double topPadding = 20.0;
    const double bottomPadding = 35.0;

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    final double calculatedMin = values.reduce((a, b) => a < b ? a : b);
    final double calculatedMax = values.reduce((a, b) => a > b ? a : b);
    final double minY = (calculatedMin - 3).clamp(0.0, 100.0).floorToDouble();
    final double maxY = ((calculatedMax + 3) > minY ? (calculatedMax + 3) : minY + 10)
        .clamp(0.0, 100.0)
        .ceilToDouble();

    // Grid garis horizontal & label sumbu Y
    final double step = (maxY - minY) / 3;
    final List<double> yLabels = [
      minY,
      minY + step,
      minY + (step * 2),
      maxY,
    ];

    final Paint gridPaint = Paint()
      ..color = AppColors.borderSoft
      ..strokeWidth = 1.0;

    for (final val in yLabels) {
      final double normalized = (val - minY) / (maxY - minY);
      final double y = topPadding + (1 - normalized) * chartHeight;

      canvas.drawLine(
        Offset(leftPadding - 8, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      final TextSpan span = TextSpan(
        text: '${val.toInt()}%',
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 9.5,
          fontWeight: FontWeight.w500,
        ),
      );
      final TextPainter tp = TextPainter(
        text: span,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(leftPadding - tp.width - 12, y - tp.height / 2));
    }

    // Koordinat titik
    final List<Offset> points = [];
    final int count = values.length;
    for (int i = 0; i < count; i++) {
      final double x = count > 1
          ? leftPadding + (i / (count - 1)) * chartWidth
          : leftPadding + chartWidth / 2;
      final double normalizedY = (values[i] - minY) / (maxY - minY);
      final double y = topPadding + (1 - normalizedY) * chartHeight;
      points.add(Offset(x, y));
    }

    // Garis putus-putus Target Nasional (19.5% jika berada di range)
    const double targetVal = 19.5;
    if (targetVal >= minY && targetVal <= maxY) {
      final double targetY =
          topPadding + (1 - ((targetVal - minY) / (maxY - minY))) * chartHeight;

      final Paint targetPaint = Paint()
        ..color = AppColors.green
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;

      const double dashWidth = 4.0;
      const double dashSpace = 4.0;
      double startX = leftPadding - 10;
      final double endX = size.width - 10;

      while (startX < endX) {
        canvas.drawLine(
          Offset(startX, targetY),
          Offset(startX + dashWidth > endX ? endX : startX + dashWidth, targetY),
          targetPaint,
        );
        startX += dashWidth + dashSpace;
      }

      // Teks Label Target Nasional
      const TextSpan targetSpan = TextSpan(
        text: 'Target 19.5%',
        style: TextStyle(
          color: AppColors.greenDark,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      );
      final TextPainter targetTp = TextPainter(
        text: targetSpan,
        textDirection: TextDirection.ltr,
      );
      targetTp.layout();
      targetTp.paint(
        canvas,
        Offset(size.width - targetTp.width - 6, targetY - targetTp.height - 3),
      );
    }

    // Gradien Area di Bawah Garis
    if (points.isNotEmpty) {
      final double bottomY = topPadding + chartHeight;
      final Path areaPath = Path();
      areaPath.moveTo(points.first.dx, bottomY);
      areaPath.lineTo(points.first.dx, points.first.dy);

      for (int i = 1; i < points.length; i++) {
        areaPath.lineTo(points[i].dx, points[i].dy);
      }
      areaPath.lineTo(points.last.dx, bottomY);
      areaPath.close();

      final Paint fillPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x33E2536F),
            Color(0x03E2536F),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(
          Rect.fromPoints(
            const Offset(0, topPadding),
            Offset(0, bottomY),
          ),
        );

      canvas.drawPath(areaPath, fillPaint);
    }

    // Garis Tren
    if (points.length > 1) {
      final Path linePath = Path();
      linePath.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }

      final Paint linePaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, linePaint);
    }

    // Titik dan Label Nilai Persentase
    final Paint dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length; i++) {
      final Offset pt = points[i];
      canvas.drawCircle(pt, 3.2, dotPaint);

      final bool isLast = i == points.length - 1;

      if (!isLast) {
        final TextSpan valSpan = TextSpan(
          text: '${values[i].toStringAsFixed(1)}%',
          style: const TextStyle(
            color: AppColors.textBody,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        );
        final TextPainter valTp = TextPainter(
          text: valSpan,
          textDirection: TextDirection.ltr,
        );
        valTp.layout();
        valTp.paint(
          canvas,
          Offset(pt.dx - valTp.width / 2, pt.dy - valTp.height - 4),
        );
      } else {
        // Badge Titik Terakhir
        final String text = '${values.last.toStringAsFixed(1)}%';
        const TextStyle badgeStyle = TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        );
        final TextPainter badgeTp = TextPainter(
          text: TextSpan(text: text, style: badgeStyle),
          textDirection: TextDirection.ltr,
        );
        badgeTp.layout();

        const double pillPadH = 6.0;
        const double pillPadV = 2.5;
        final double pillW = badgeTp.width + pillPadH * 2;
        final double pillH = badgeTp.height + pillPadV * 2;
        final Rect pillRect = Rect.fromCenter(
          center: Offset(pt.dx - 2, pt.dy - pillH / 2 - 4),
          width: pillW,
          height: pillH,
        );

        final Paint pillPaint = Paint()
          ..color = AppColors.primaryDark
          ..style = PaintingStyle.fill;

        canvas.drawRRect(
          RRect.fromRectAndRadius(pillRect, const Radius.circular(10)),
          pillPaint,
        );

        badgeTp.paint(
          canvas,
          Offset(pillRect.left + pillPadH, pillRect.top + pillPadV),
        );
      }

      // Label Bulan pada Sumbu X
      if (i < months.length) {
        final bool isCurrent = i == months.length - 1;
        // Ambil nama pendek jika format 'May 2025'
        final String shortLabel = months[i].length > 8
            ? months[i].substring(0, 3)
            : months[i];

        final TextSpan monthSpan = TextSpan(
          text: shortLabel,
          style: TextStyle(
            color: isCurrent ? AppColors.primaryDark : AppColors.textMuted,
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
          ),
        );
        final TextPainter monthTp = TextPainter(
          text: monthSpan,
          textDirection: TextDirection.ltr,
        );
        monthTp.layout();
        monthTp.paint(
          canvas,
          Offset(pt.dx - monthTp.width / 2, size.height - bottomPadding + 14),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StuntingPrevalenceChartPainter oldDelegate) {
    return oldDelegate.months != months || oldDelegate.values != values;
  }
}
