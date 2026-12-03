import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';

/// Menampilkan grafik KMS kader, pemilih metrik, status, dan legenda.
class KaderGrowthChartCard extends StatelessWidget {
  final String activeChartKey;
  final ValueChanged<String> onChartTabChanged;
  final Map<String, GrowthChartModel> charts;
  final String? childName;
  final String? statusTerkini;
  final double? zScoreTerkini;

  /// Menerima seri grafik dan callback untuk metrik yang dipilih.
  const KaderGrowthChartCard({
    super.key,
    required this.activeChartKey,
    required this.onChartTabChanged,
    required this.charts,
    this.childName,
    this.statusTerkini,
    this.zScoreTerkini,
  });

  /// Menyusun kartu grafik KMS yang menyesuaikan lebar layar.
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E5EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bersih: Judul + Tombol Perbesar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grafik Pertumbuhan (KMS)',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (chart != null)
                InkWell(
                  // Buka grafik terpilih dalam tampilan layar penuh.
                  onTap: () => _showFullscreenModal(context, chart),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFF0E5EB)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fullscreen_rounded,
                          size: 16,
                          color: Color(0xFFBE3455),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFBE3455),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Selector Metrik Ringkas 1 Baris: Tinggi (TB) | Berat (BB) | Gizi (BB/TB)
          if (chartKeys.isNotEmpty) ...[
            _buildMetricChips(chartKeys, activeKey),
            const SizedBox(height: 12),
          ],

          if (chart == null)
            const _EmptyGrowthCharts()
          else ...[
            // Status Singkat 1 Baris (Bebas Teks Panjang)
            _buildOneLineStatusPill(),
            const SizedBox(height: 10),

            // Canvas Grafik KMS
            Container(
              height: 260,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: CustomPaint(
                painter: _WebGrowthChartPainter(chart, isFullscreen: false),
                child: const SizedBox.expand(),
              ),
            ),

            const SizedBox(height: 12),

            // Legenda Sederhana 1 Baris (3 Warna Pokok Standar KMS)
            const _SimpleKmsLegends(),
          ],
        ],
      ),
    );
  }

  /// Membuat tab metrik ringkas untuk memilih seri grafik KMS.
  Widget _buildMetricChips(List<String> chartKeys, String? activeKey) {
    return Row(
      children: chartKeys.map((key) {
        // Ubah setiap kunci grafik menjadi chip dengan label dan status aktif.
        final isActive = key == activeKey;
        final label = switch (key) {
          'tb-u' => 'Tinggi (TB)',
          'bb-u' => 'Berat (BB)',
          'bb-tb' => 'Gizi (BB/TB)',
          _ => key.toUpperCase(),
        };

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              // Laporkan pilihan metrik ke halaman profil kader.
              onTap: () => onChartTabChanged(key),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFFBE3455) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? const Color(0xFFBE3455) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isActive ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }

  /// Membuat badge status pertumbuhan untuk area di atas grafik.
  Widget _buildOneLineStatusPill() {
    final status = statusTerkini?.trim() ?? 'Normal';
    final isNormal = status.toLowerCase().contains('normal') ||
        status.toLowerCase().contains('baik');
    final isDanger = status.toLowerCase().contains('sangat pendek') ||
        status.toLowerCase().contains('gizi buruk');

    final Color bgColor = isDanger
        ? const Color(0xFFFFF1F2)
        : (isNormal ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB));
    final Color borderColor = isDanger
        ? const Color(0xFFFECDD3)
        : (isNormal ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A));
    final Color textColor = isDanger
        ? const Color(0xFFE11D48)
        : (isNormal ? const Color(0xFF16A34A) : const Color(0xFFD97706));
    final IconData icon = isDanger
        ? Icons.warning_amber_rounded
        : (isNormal ? Icons.check_circle_rounded : Icons.info_outline_rounded);

    final String statusText = isDanger
        ? 'Perlu Perhatian & Pemantauan Khusus'
        : (isNormal ? 'Tumbuh Normal di Jalur Hijau' : 'Status: $status (Perlu Pemantauan)');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Membuka grafik interaktif yang dapat diperbesar pada layar penuh.
  void _showFullscreenModal(BuildContext context, GrowthChartModel chart) {
    showDialog(
      context: context,
      // Bangun dialog penuh dengan judul grafik dan area zoom.
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: const Color(0xFFFBF6F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: Color(0xFF1E293B)),
              // Tutup dialog dan kembali ke kartu grafik profil.
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text(
              chart.chartTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0E5EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.swipe_rounded, size: 18, color: Color(0xFFBE3455)),
                        SizedBox(width: 6),
                        Text(
                          'Geser kiri-kanan untuk melihat grafik lengkap',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 440,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: InteractiveViewer(
                          constrained: false,
                          boundaryMargin: const EdgeInsets.all(double.infinity),
                          minScale: 0.6,
                          maxScale: 4.0,
                          child: SizedBox(
                            width: 900,
                            height: 440,
                            child: CustomPaint(
                              painter: _WebGrowthChartPainter(chart, isFullscreen: true),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SimpleKmsLegends(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Legenda Sederhana 1 Baris (Hijau: Normal, Kuning: Waspada, Merah: Perlu Rujukan)
class _SimpleKmsLegends extends StatelessWidget {
  /// Membuat legenda empat warna untuk kurva dan titik pengukuran.
  const _SimpleKmsLegends();

  /// Menyusun daftar penjelas warna di bawah grafik.
  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _LegendDot(color: Color(0xFF86EFAC), label: 'Normal (Hijau)'),
        _LegendDot(color: Color(0xFFFDE047), label: 'Waspada (Kuning)'),
        _LegendDot(color: Color(0xFFFCA5A5), label: 'Perlu Rujukan'),
        _LegendDot(color: Color(0xFFBE3455), label: 'Titik Pengukuran'),
      ],
    );
  }
}

/// Menampilkan satu titik warna dan keterangannya di legenda grafik.
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  /// Menyimpan warna dan teks penjelas untuk satu entri legenda.
  const _LegendDot({required this.color, required this.label});

  /// Menampilkan simbol warna berdampingan dengan labelnya.
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}

/// Menampilkan pesan ketika data grafik KMS belum tersedia.
class _EmptyGrowthCharts extends StatelessWidget {
  /// Membuat tampilan kosong untuk grafik yang belum memiliki seri.
  const _EmptyGrowthCharts();

  /// Menampilkan keterangan bahwa grafik belum tersedia.
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Text(
        'Grafik pertumbuhan belum tersedia.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      ),
    ),
  );
}

/// Menggambar kurva WHO dan titik antropometri pada grafik KMS kader.
class _WebGrowthChartPainter extends CustomPainter {
  final GrowthChartModel chart;
  final bool isFullscreen;

  /// Membuat painter dengan ukuran normal atau mode layar penuh.
  const _WebGrowthChartPainter(this.chart, {this.isFullscreen = false});

  /// Menentukan area plot sesuai ruang yang tersedia pada mode tampilan.
  Rect _chartRect(Size size) => isFullscreen
      ? Rect.fromLTRB(52, 18, size.width - 24, size.height - 48)
      : Rect.fromLTRB(44, 14, size.width - 20, size.height - 44);

  /// Memetakan koordinat data ke posisi piksel di dalam area plot.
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

  /// Menghubungkan daftar koordinat menjadi jalur gambar.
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

  /// Menggambar zona, grid, kurva acuan, pengukuran, dan label grafik.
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
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    _drawAxisLabels(canvas, size, chartArea);
    _drawCurveEndLabels(canvas, chartArea);
    _drawEmptyMessage(canvas, chartArea);
  }

  /// Menggambar garis bantu sumbu X dan Y dari grid atau tick grafik.
  void _drawGrid(Canvas canvas, Rect plot) {
    if (chart.xMinorGrid.isNotEmpty) {
      for (final line in chart.xMinorGrid) {
        final x = _project(
          GrowthChartCoordinate(x: line.position, y: chart.bounds.top),
          plot,
        ).dx;
        final color = line.isYear
            ? const Color(0xFFCBD5E1)
            : line.isStep
            ? const Color(0xFFE2E8F0)
            : const Color(0xFFF1F5F9);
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
            ..color = const Color(0xFFE2E8F0)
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
            ? const Color(0xFFCBD5E1)
            : line.isMajor
            ? const Color(0xFFE2E8F0)
            : const Color(0xFFF1F5F9);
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
            ..color = const Color(0xFFE2E8F0)
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  /// Menggambar setiap kurva batas Z-score WHO pada area plot.
  void _drawCurves(Canvas canvas, Rect plot) {
    for (final curve in chart.whoCurves) {
      if (curve.points.length < 2) continue;
      canvas.drawPath(
        _pathFor(curve.points, plot),
        Paint()
          ..color = _curveColor(curve.tone)
          ..style = PaintingStyle.stroke
          ..strokeWidth = curve.tone == 'median' ? (isFullscreen ? 2.6 : 2.2) : (isFullscreen ? 2.0 : 1.7)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// Menggambar garis dan titik hasil ukur beserta label pada pengukuran terbaru.
  void _drawMeasurements(Canvas canvas, Rect plot) {
    if (chart.points.length > 1) {
      canvas.drawPath(
        _pathFor(chart.points, plot),
        Paint()
          ..color = const Color(0xFFBE3455)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isFullscreen ? 3.2 : 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final point in chart.points) {
      final offset = _project(point, plot);
      canvas.drawCircle(offset, isFullscreen ? 5.8 : 4.8, Paint()..color = Colors.white);
      canvas.drawCircle(
        offset,
        isFullscreen ? 4.2 : 3.4,
        Paint()
          ..color = const Color(0xFFBE3455)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    // Callout bubble di titik pengukuran terakhir
    if (chart.points.isNotEmpty) {
      _drawCalloutBubble(canvas, chart.points.last, plot);
    }
  }

  /// Membuat balon label yang tetap berada di dalam area plot.
  void _drawCalloutBubble(Canvas canvas, GrowthChartCoordinate point, Rect plot) {
    final dotOffset = _project(point, plot);

    // Ambil label dari tooltip (mis. "78.5 cm • 14 Bln") atau build dari x/y
    final tooltipText = point.tooltip.isNotEmpty
        ? point.tooltip
        : '${point.y.toStringAsFixed(1)} • ${point.x.toInt()} Bln';

    final double bubbleFontSize = isFullscreen ? 11.5 : 9.5;
    final double bubblePadH = isFullscreen ? 10.0 : 7.0;
    final double bubblePadV = isFullscreen ? 6.0 : 4.5;
    final double arrowH = isFullscreen ? 7.0 : 5.0;
    final double cornerR = isFullscreen ? 8.0 : 6.0;

    // Ukur teks agar bubble pas
    final tp = TextPainter(
      text: TextSpan(
        text: tooltipText,
        style: TextStyle(
          color: Colors.white,
          fontSize: bubbleFontSize,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 200);

    final bubbleW = tp.width + bubblePadH * 2;
    final bubbleH = tp.height + bubblePadV * 2;

    // Posisikan bubble di atas titik, clamped agar tidak keluar plot
    double bubbleLeft = dotOffset.dx - bubbleW / 2;
    bubbleLeft = bubbleLeft.clamp(plot.left, plot.right - bubbleW);
    final bubbleTop = (dotOffset.dy - bubbleH - arrowH - (isFullscreen ? 6 : 4))
        .clamp(plot.top, plot.bottom - bubbleH - arrowH);

    final bubbleRect = Rect.fromLTWH(bubbleLeft, bubbleTop, bubbleW, bubbleH);

    // Shadow tipis
    canvas.drawRRect(
      RRect.fromRectAndRadius(bubbleRect.inflate(1), Radius.circular(cornerR + 1)),
      Paint()..color = const Color(0x22000000),
    );

    // Bubble fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(bubbleRect, Radius.circular(cornerR)),
      Paint()..color = const Color(0xFFBE3455),
    );

    // Arrow segitiga kecil di bawah bubble mengarah ke titik
    final arrowTipX = dotOffset.dx.clamp(bubbleLeft + 8, bubbleLeft + bubbleW - 8);
    final arrowPath = Path()
      ..moveTo(arrowTipX - 5, bubbleRect.bottom)
      ..lineTo(arrowTipX + 5, bubbleRect.bottom)
      ..lineTo(arrowTipX, bubbleRect.bottom + arrowH)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = const Color(0xFFBE3455));

    // Teks dalam bubble
    tp.paint(
      canvas,
      Offset(bubbleRect.left + bubblePadH, bubbleRect.top + bubblePadV),
    );
  }

  /// Menggambar nilai tick serta judul sumbu sesuai ukuran grafik.
  void _drawAxisLabels(Canvas canvas, Size size, Rect plot) {
    final double tickFontSize = isFullscreen ? 11.0 : 9.5;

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
        fontSize: tickFontSize,
        color: const Color(0xFF334155),
        weight: FontWeight.w700,
        align: TextAlign.right,
      );
    }

    for (final tick in chart.xTicks) {
      var label = tick.label;
      if (size.width < 500 && !isFullscreen) {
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
        fontSize: isFullscreen ? 10.5 : (chart.xTicks.length > 8 ? 8.5 : 9.2),
        color: const Color(0xFF334155),
        weight: FontWeight.w700,
        align: TextAlign.center,
      );
    }

    if (chart.xAxisTitle.isNotEmpty) {
      _paintText(
        canvas,
        chart.xAxisTitle,
        Offset(plot.center.dx, size.height - 2),
        fontSize: isFullscreen ? 11.5 : 10.0,
        color: const Color(0xFF1E293B),
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
    }

    if (chart.yAxisTitle.isNotEmpty) {
      canvas.save();
      canvas.translate(12, plot.center.dy);
      canvas.rotate(-math.pi / 2);
      _paintText(
        canvas,
        chart.yAxisTitle,
        Offset.zero,
        fontSize: isFullscreen ? 11.5 : 10.0,
        color: const Color(0xFF1E293B),
        weight: FontWeight.w800,
        align: TextAlign.center,
      );
      canvas.restore();
    }
  }

  /// Menempatkan label singkat pada ujung setiap kurva WHO.
  void _drawCurveEndLabels(Canvas canvas, Rect plot) {
    for (final curve in chart.whoCurves) {
      _paintText(
        canvas,
        curve.shortLabel,
        Offset(plot.right + 6, _project(curve.end, plot).dy),
        fontSize: isFullscreen ? 10.5 : 9.5,
        color: _curveColor(curve.tone),
        weight: FontWeight.w800,
        align: TextAlign.left,
      );
    }
  }

  /// Menggambar keadaan kosong jika grafik belum memiliki titik pengukuran.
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
      fontSize: 12,
      color: const Color(0xFF1E293B),
      weight: FontWeight.w800,
      align: TextAlign.center,
    );
    _paintText(
      canvas,
      chart.emptyCopy,
      Offset(box.center.dx, box.center.dy + 10),
      fontSize: 10,
      color: const Color(0xFF64748B),
      weight: FontWeight.w600,
      align: TextAlign.center,
      maxWidth: box.width - 14,
    );
  }

  /// Melukis teks dengan perataan, batas lebar, dan gaya yang ditentukan.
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

  /// Memilih warna bidang latar berdasarkan kategori zona pertumbuhan.
  Color _zoneColor(String tone) => switch (tone) {
    'normal' => const Color(0xFFDCFCE7),
    'warning' => const Color(0xFFFEF9C3),
    'danger' => const Color(0xFFFEE2E2),
    'overweight' => const Color(0xFFFEF3C7),
    'obese' => const Color(0xFFFFE4E6),
    _ => Colors.transparent,
  };

  /// Memilih warna garis kurva berdasarkan kategori Z-score.
  Color _curveColor(String tone) => switch (tone) {
    'neutral' => const Color(0xFF475569),
    'green' => const Color(0xFF16A34A),
    'median' => const Color(0xFF15803D),
    'amber' => const Color(0xFFD97706),
    'red' => const Color(0xFFDC2626),
    _ => const Color(0xFF64748B),
  };

  /// Menyediakan label aksesibilitas untuk titik hasil pengukuran.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
    final plot = _chartRect(size);

    // Petakan setiap titik grafik menjadi area semantik yang dapat dipilih.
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

  /// Gambar ulang hanya jika data grafik atau mode tampilannya berubah.
  @override
  bool shouldRepaint(covariant _WebGrowthChartPainter oldDelegate) =>
      oldDelegate.chart != chart || oldDelegate.isFullscreen != isFullscreen;
}
