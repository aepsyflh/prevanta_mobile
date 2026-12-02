import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StuntingTrendChart extends StatelessWidget {
  final List<String>? labels;
  final List<double>? values;
  final double? latestPrevalence;
  final VoidCallback? onExport;

  const StuntingTrendChart({
    super.key,
    this.labels,
    this.values,
    this.latestPrevalence,
    this.onExport,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E5EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon, Judul, Subtitle, Tombol Ekspor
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
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF2F4),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Icons.show_chart_rounded,
                            size: 15,
                            color: Color(0xFFBE3455),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'ANALISIS LONGITUDINAL',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFBE3455),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Tren Prevalensi Stunting',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      periodText,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              if (onExport != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onExport,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFF0E5EB)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.download_rounded,
                          size: 14,
                          color: Color(0xFFBE3455),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Ekspor',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFBE3455),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 14),

          // Banner Evaluasi Kinerja (Elegan & Bernada Positif/Waspada)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isImproving ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isImproving ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
              ),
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
                          isImproving ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                          size: 15,
                          color: isImproving ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Evaluasi ${displayValues.length} Bulan Terakhir',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isImproving ? const Color(0xFF15803D) : const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isImproving ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Text(
                        isImproving ? 'Tren Membaik' : 'Perlu Pantauan',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isImproving ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      color: const Color(0xFF475569),
                      height: 1.45,
                    ),
                    children: [
                      TextSpan(
                        text: isImproving
                            ? 'Prevalensi stunting berhasil ditekan dari '
                            : 'Prevalensi stunting berubah dari ',
                      ),
                      TextSpan(
                        text: '${firstVal.toStringAsFixed(1).replaceAll('.', ',')}%',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const TextSpan(text: ' menjadi '),
                      TextSpan(
                        text: '${lastVal.toStringAsFixed(1).replaceAll('.', ',')}%',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: isImproving ? const Color(0xFF16A34A) : const Color(0xFFBE3455),
                        ),
                      ),
                      TextSpan(
                        text: isImproving
                            ? ' berkat intervensi posyandu yang konsisten.'
                            : ' pendampingan nutrisi lebih lanjut disarankan.',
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
      ..color = const Color(0xFFF1F5F9)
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
        style: GoogleFonts.inter(
          color: const Color(0xFF94A3B8),
          fontSize: 9.5,
          fontWeight: FontWeight.w500,
        ),
      );
      final TextPainter tp = TextPainter(
        text: span,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(leftPadding - tp.width - 10, y - tp.height / 2));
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
        ..color = const Color(0xFF16A34A).withValues(alpha: 0.6)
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
      final TextSpan targetSpan = TextSpan(
        text: 'Target 19.5%',
        style: GoogleFonts.inter(
          color: const Color(0xFF15803D),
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
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFBE3455).withValues(alpha: 0.16),
            const Color(0xFFBE3455).withValues(alpha: 0.01),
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

    // Garis Tren Berry Elegan
    if (points.length > 1) {
      final Path linePath = Path();
      linePath.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }

      final Paint linePaint = Paint()
        ..color = const Color(0xFFBE3455)
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, linePaint);
    }

    // Titik dan Label Nilai Persentase
    final Paint dotPaint = Paint()
      ..color = const Color(0xFFBE3455)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length; i++) {
      final Offset pt = points[i];
      canvas.drawCircle(pt, 3.4, Paint()..color = Colors.white);
      canvas.drawCircle(pt, 2.6, dotPaint);

      final bool isLast = i == points.length - 1;

      if (!isLast) {
        final TextSpan valSpan = TextSpan(
          text: '${values[i].toStringAsFixed(1).replaceAll('.', ',')}%',
          style: GoogleFonts.inter(
            color: const Color(0xFF64748B),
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
        // Badge Titik Terakhir (Berry Pill)
        final String text = '${values.last.toStringAsFixed(1).replaceAll('.', ',')}%';
        final TextStyle badgeStyle = GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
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
          ..color = const Color(0xFFBE3455)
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
        final String shortLabel = months[i].length > 8
            ? months[i].substring(0, 3)
            : months[i];

        final TextSpan monthSpan = TextSpan(
          text: shortLabel,
          style: GoogleFonts.inter(
            color: isCurrent ? const Color(0xFFBE3455) : const Color(0xFF64748B),
            fontSize: 10.5,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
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
