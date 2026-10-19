import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class StuntingTrendChart extends StatelessWidget {
  const StuntingTrendChart({super.key});

  @override
  Widget build(BuildContext context) {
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
                      'Periode Mei – Oktober 2025',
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
                        const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Evaluasi Kinerja 6 Bulan',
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
                        color: AppColors.greenTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Tren Membaik',
                        style: AppTextStyles.badge.copyWith(
                          fontSize: 10.5,
                          color: AppColors.greenDark,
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
                    children: const [
                      TextSpan(text: 'Prevalensi turun konsisten dari '),
                      TextSpan(
                        text: '26.5%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      TextSpan(text: ' ke '),
                      TextSpan(
                        text: '21.9%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      TextSpan(
                        text: ' didukung intervensi PMT protein hewani.',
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
                  painter: _StuntingPrevalenceChartPainter(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Tag Verifikasi Penurunan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: AppColors.green,
                ),
                const SizedBox(width: 6),
                Text(
                  'Penurunan stunting 6 bulan berturut-turut terverifikasi',
                  style: AppTextStyles.captionMedium.copyWith(
                    fontSize: 11,
                    color: AppColors.textBody,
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

class _StuntingPrevalenceChartPainter extends CustomPainter {
  final List<String> months = const ['Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt'];
  final List<double> values = const [26.5, 25.2, 24.1, 23.3, 22.4, 21.9];

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPadding = 30.0;
    const double rightPadding = 16.0;
    const double topPadding = 20.0;
    const double bottomPadding = 35.0;

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    const double minY = 18.0;
    const double maxY = 30.0;

    // Grid garis horizontal & label sumbu Y
    final List<double> yLabels = [18.0, 22.0, 26.0, 30.0];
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
    for (int i = 0; i < values.length; i++) {
      final double x = leftPadding + (i / (values.length - 1)) * chartWidth;
      final double normalizedY = (values[i] - minY) / (maxY - minY);
      final double y = topPadding + (1 - normalizedY) * chartHeight;
      points.add(Offset(x, y));
    }

    // Garis putus-putus Target Nasional
    const double targetVal = 19.5;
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
      text: 'Target Nasional',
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

    // Gradien Area di Bawah Garis
    final Path areaPath = Path();
    areaPath.moveTo(points.first.dx, targetY);
    areaPath.lineTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      areaPath.lineTo(points[i].dx, points[i].dy);
    }
    areaPath.lineTo(points.last.dx, targetY);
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
          Offset(0, targetY),
        ),
      );

    canvas.drawPath(areaPath, fillPaint);

    // Garis Tren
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
        // Badge Titik Terakhir (21.9%)
        const String text = '21.9%';
        const TextStyle badgeStyle = TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        );
        final TextPainter badgeTp = TextPainter(
          text: const TextSpan(text: text, style: badgeStyle),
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
      final bool isCurrent = i == months.length - 1;
      final TextSpan monthSpan = TextSpan(
        text: months[i],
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
