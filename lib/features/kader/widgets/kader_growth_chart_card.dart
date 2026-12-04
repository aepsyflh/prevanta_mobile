import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';

/// Palet warna plot anak yang diselaraskan penuh dengan redesain KMS Web.
const Color _kChildNavy = Color(0xFF1B2A4A);
const Color _kChildLatestNavy = Color(0xFF0F294A);
const Color _kChildActiveMaroon = Color(0xFF8F2845);
const Color _kTooltipBg = Color(0xF5142038);
const Color _kTooltipBadgeBg = Color(0xEBB43A5A);

/// Mode kepadatan titik berdasarkan jarak piksel aktual antar titik pada kanvas.
enum KmsPointDensityMode { sparse, medium, dense, ultraDense }

/// Profil ukuran garis dan titik plot KMS yang adaptif terhadap lebar kanvas.
class KmsPointVisualMetrics {
  final KmsPointDensityMode mode;
  final double pointRadius;
  final double haloWidth;
  final double lineWidth;
  final double latestPointRadius;
  final double latestHaloWidth;
  final double activePointRadius;
  final bool applyMarkerThinning;
  final double minVisibleSpacing;

  const KmsPointVisualMetrics({
    required this.mode,
    required this.pointRadius,
    required this.haloWidth,
    required this.lineWidth,
    required this.latestPointRadius,
    required this.latestHaloWidth,
    required this.activePointRadius,
    required this.applyMarkerThinning,
    required this.minVisibleSpacing,
  });

  /// Menghitung profil kepadatan titik berdasarkan jarak Euclidean minimum (`dp`) pada kanvas.
  factory KmsPointVisualMetrics.fromProjectedPoints(
    List<Offset> projectedPoints, {
    bool isFullscreen = false,
  }) {
    if (projectedPoints.length <= 1) {
      return const KmsPointVisualMetrics(
        mode: KmsPointDensityMode.sparse,
        pointRadius: 3.0,
        haloWidth: 1.3,
        lineWidth: 2.0,
        latestPointRadius: 4.2,
        latestHaloWidth: 1.5,
        activePointRadius: 5.0,
        applyMarkerThinning: false,
        minVisibleSpacing: 0.0,
      );
    }

    double minDistance = double.infinity;
    for (int i = 1; i < projectedPoints.length; i++) {
      final distance = (projectedPoints[i] - projectedPoints[i - 1]).distance;
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    if (minDistance < 5.0) {
      return KmsPointVisualMetrics(
        mode: KmsPointDensityMode.ultraDense,
        pointRadius: 1.2,
        haloWidth: 0.6,
        lineWidth: 1.4,
        latestPointRadius: 2.6,
        latestHaloWidth: 1.2,
        activePointRadius: 3.6,
        applyMarkerThinning: !isFullscreen,
        minVisibleSpacing: isFullscreen ? 0.0 : 4.5,
      );
    }

    if (minDistance < 10.0) {
      return const KmsPointVisualMetrics(
        mode: KmsPointDensityMode.dense,
        pointRadius: 1.6,
        haloWidth: 0.8,
        lineWidth: 1.4,
        latestPointRadius: 2.7,
        latestHaloWidth: 1.2,
        activePointRadius: 3.8,
        applyMarkerThinning: false,
        minVisibleSpacing: 0.0,
      );
    }

    if (minDistance < 18.0) {
      return const KmsPointVisualMetrics(
        mode: KmsPointDensityMode.medium,
        pointRadius: 2.2,
        haloWidth: 1.0,
        lineWidth: 1.75,
        latestPointRadius: 3.5,
        latestHaloWidth: 1.4,
        activePointRadius: 4.5,
        applyMarkerThinning: false,
        minVisibleSpacing: 0.0,
      );
    }

    return const KmsPointVisualMetrics(
      mode: KmsPointDensityMode.sparse,
      pointRadius: 3.0,
      haloWidth: 1.3,
      lineWidth: 2.0,
      latestPointRadius: 4.2,
      latestHaloWidth: 1.5,
      activePointRadius: 5.0,
      applyMarkerThinning: false,
      minVisibleSpacing: 0.0,
    );
  }
}

/// Menentukan indeks titik yang digambar secara visual (Opsi 1: thinning di mode `ultraDense` Compact).
/// Titik pertama, titik aktif (`selectedIndex`), dan titik terbaru (`latestIndex`) selalu dipertahankan.
List<int> resolveVisibleKmsMarkerIndices(
  List<Offset> projectedPoints, {
  required int latestIndex,
  int? selectedIndex,
  required KmsPointVisualMetrics metrics,
}) {
  final count = projectedPoints.length;
  if (count == 0) return const [];
  if (!metrics.applyMarkerThinning || count <= 2) {
    return List<int>.generate(count, (index) => index, growable: false);
  }

  final visible = <int>[0];
  Offset lastDrawn = projectedPoints.first;
  final Offset? latestOffset =
      latestIndex >= 0 && latestIndex < count ? projectedPoints[latestIndex] : null;

  for (int i = 1; i < count; i++) {
    if (i == latestIndex || i == selectedIndex) {
      continue;
    }

    final current = projectedPoints[i];
    if ((current - lastDrawn).distance < metrics.minVisibleSpacing) {
      continue;
    }

    if (latestOffset != null &&
        (current - latestOffset).distance < metrics.minVisibleSpacing * 0.85) {
      continue;
    }

    visible.add(i);
    lastDrawn = current;
  }

  if (latestIndex >= 0 && latestIndex < count && !visible.contains(latestIndex)) {
    visible.add(latestIndex);
  }
  if (selectedIndex != null &&
      selectedIndex >= 0 &&
      selectedIndex < count &&
      !visible.contains(selectedIndex)) {
    visible.add(selectedIndex);
  }

  return visible;
}

/// Mencari indeks titik pengukuran terdekat dari lokasi sentuhan (memindai seluruh titik).
int? findNearestKmsPointIndex(
  Offset tapPosition,
  List<Offset> projectedPoints, {
  double maxHitRadius = 24.0,
}) {
  int? nearestIndex;
  double nearestDistance = maxHitRadius;

  for (int i = 0; i < projectedPoints.length; i++) {
    final distance = (projectedPoints[i] - tapPosition).distance;
    if (distance <= nearestDistance) {
      nearestDistance = distance;
      nearestIndex = i;
    }
  }

  return nearestIndex;
}

/// Menentukan area plot sesuai ruang yang tersedia pada mode Compact atau Fullscreen.
Rect computeKmsChartPlotRect(Size size, {required bool isFullscreen}) =>
    isFullscreen
        ? Rect.fromLTRB(52, 18, size.width - 24, size.height - 48)
        : Rect.fromLTRB(44, 14, size.width - 20, size.height - 44);

/// Memetakan koordinat data grafik ke posisi piksel logis di dalam area plot.
Offset projectKmsChartPoint(
  GrowthChartCoordinate point,
  GrowthChartBounds bounds,
  Rect plot,
) {
  final horizontalSpan = bounds.right - bounds.left;
  final verticalSpan = bounds.bottom - bounds.top;
  final horizontalRatio =
      horizontalSpan == 0 ? 0.5 : (point.x - bounds.left) / horizontalSpan;
  final verticalRatio =
      verticalSpan == 0 ? 0.5 : (point.y - bounds.top) / verticalSpan;

  return Offset(
    plot.left + horizontalRatio * plot.width,
    plot.top + verticalRatio * plot.height,
  );
}

/// Menampilkan grafik KMS bersama (Kader, Bidan, Orang Tua), pemilih metrik, status, dan legenda.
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
              const Flexible(
                child: Text(
                  'Grafik Pertumbuhan (KMS)',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (chart != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  // Buka grafik terpilih dalam tampilan layar penuh.
                  onTap: () => _showFullscreenModal(context, chart),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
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

            // Canvas Grafik KMS Interaktif (Tap-to-Inspect)
            Container(
              height: 260,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: _InteractiveGrowthChartCanvas(
                chart: chart,
                isFullscreen: false,
              ),
            ),

            if (chart.points.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app_rounded,
                    size: 13,
                    color: Color(0xFF64748B),
                  ),
                  SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Ketuk titik pada grafik untuk melihat detail pengukuran',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // Legenda Sederhana 1 Baris (Warna Pokok Standar KMS + Plot Navy)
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
              onTap: () => onChartTabChanged(key),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFBE3455)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFFBE3455)
                        : const Color(0xFFE2E8F0),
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
    final isNormal =
        status.toLowerCase().contains('normal') ||
        status.toLowerCase().contains('baik');
    final isDanger =
        status.toLowerCase().contains('sangat pendek') ||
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
        : (isNormal
              ? 'Tumbuh Normal di Jalur Hijau'
              : 'Status: $status (Perlu Pemantauan)');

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

  /// Membuka grafik interaktif yang dapat diperbesar & diketuk pada layar penuh.
  void _showFullscreenModal(BuildContext context, GrowthChartModel chart) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: const Color(0xFFFBF6F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: Color(0xFF1E293B)),
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text(
              chart.chartTitle.isNotEmpty ? chart.chartTitle : chart.label,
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
                        Icon(
                          Icons.swipe_rounded,
                          size: 18,
                          color: Color(0xFFBE3455),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Cubit untuk zoom, geser, atau ketuk titik untuk detail',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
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
                            child: _InteractiveGrowthChartCanvas(
                              chart: chart,
                              isFullscreen: true,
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

/// Kanvas grafik KMS interaktif dengan dukungan tap-to-inspect dan tooltip melayang instan.
class _InteractiveGrowthChartCanvas extends StatefulWidget {
  final GrowthChartModel chart;
  final bool isFullscreen;

  const _InteractiveGrowthChartCanvas({
    required this.chart,
    required this.isFullscreen,
  });

  @override
  State<_InteractiveGrowthChartCanvas> createState() =>
      _InteractiveGrowthChartCanvasState();
}

class _InteractiveGrowthChartCanvasState
    extends State<_InteractiveGrowthChartCanvas> {
  int? _selectedPointIndex;

  @override
  void didUpdateWidget(covariant _InteractiveGrowthChartCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chart != widget.chart) {
      _selectedPointIndex = null;
    }
  }

  void _handleTap(TapUpDetails details, Size size) {
    final points = widget.chart.points;
    if (points.isEmpty) return;

    final plot = computeKmsChartPlotRect(
      size,
      isFullscreen: widget.isFullscreen,
    );
    final projected = points
        .map((point) => projectKmsChartPoint(point, widget.chart.bounds, plot))
        .toList(growable: false);

    final hitIndex = findNearestKmsPointIndex(
      details.localPosition,
      projected,
      maxHitRadius: widget.isFullscreen ? 26.0 : 24.0,
    );

    setState(() {
      if (hitIndex == null || hitIndex == _selectedPointIndex) {
        _selectedPointIndex = null;
      } else {
        _selectedPointIndex = hitIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final points = widget.chart.points;
        final validSelected =
            _selectedPointIndex != null &&
                _selectedPointIndex! >= 0 &&
                _selectedPointIndex! < points.length
            ? _selectedPointIndex
            : null;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleTap(details, size),
                child: CustomPaint(
                  painter: _WebGrowthChartPainter(
                    widget.chart,
                    isFullscreen: widget.isFullscreen,
                    selectedPointIndex: validSelected,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            if (validSelected != null)
              _buildFloatingTooltip(
                size: size,
                selectedIndex: validSelected,
              ),
          ],
        );
      },
    );
  }

  Widget _buildFloatingTooltip({
    required Size size,
    required int selectedIndex,
  }) {
    final point = widget.chart.points[selectedIndex];
    final isLatest = selectedIndex == widget.chart.latestPointIndex;
    final plot = computeKmsChartPlotRect(
      size,
      isFullscreen: widget.isFullscreen,
    );
    final anchor = projectKmsChartPoint(point, widget.chart.bounds, plot);

    final tooltipText = point.tooltip.isNotEmpty
        ? point.tooltip
        : '${widget.chart.label}: ${point.y.toStringAsFixed(1)}';

    final double maxTooltipWidth = math.min(
      widget.isFullscreen ? 310.0 : 230.0,
      math.max(140.0, size.width - 12),
    );
    const double estimatedHeight = 68.0;
    const double margin = 4.0;

    final double left = (anchor.dx - maxTooltipWidth / 2).clamp(
      margin,
      math.max(margin, size.width - maxTooltipWidth - margin),
    );

    final bool showBelow = anchor.dy < (estimatedHeight + 16);
    final double top = showBelow
        ? (anchor.dy + 14).clamp(
            margin,
            math.max(margin, size.height - estimatedHeight - margin),
          )
        : (anchor.dy - estimatedHeight - 12).clamp(
            margin,
            math.max(margin, size.height - estimatedHeight - margin),
          );

    return Positioned(
      left: left,
      top: top,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxTooltipWidth),
        child: Material(
          color: Colors.transparent,
          child: Container(
            key: const ValueKey('kms_floating_tooltip'),
            padding: const EdgeInsets.fromLTRB(10, 7, 8, 8),
            decoration: BoxDecoration(
              color: _kTooltipBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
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
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: _kTooltipBadgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Terbaru',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        tooltipText,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: widget.isFullscreen ? 11.5 : 10.5,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  key: const ValueKey('kms_tooltip_close_button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedPointIndex = null),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Legenda Sederhana 1 Baris (Hijau: Normal, Kuning: Waspada, Merah: Perlu Rujukan, Navy: Titik Pengukuran)
class _SimpleKmsLegends extends StatelessWidget {
  const _SimpleKmsLegends();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 14,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _LegendDot(color: Color(0xFF86EFAC), label: 'Normal (Hijau)'),
        _LegendDot(color: Color(0xFFFDE047), label: 'Waspada (Kuning)'),
        _LegendDot(color: Color(0xFFFCA5A5), label: 'Perlu Rujukan'),
        _LegendLineDot(color: _kChildNavy, label: 'Titik Pengukuran'),
      ],
    );
  }
}

/// Menampilkan satu titik warna dan keterangannya di legenda grafik.
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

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

/// Menampilkan simbol garis + titik solid navy ber-halo putih di legenda (selaras plot aktual & Web).
class _LegendLineDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendLineDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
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
                width: 7.5,
                height: 7.5,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

/// Menampilkan pesan ketika data grafik KMS belum tersedia.
class _EmptyGrowthCharts extends StatelessWidget {
  const _EmptyGrowthCharts();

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

/// Menggambar kurva WHO dan titik antropometri adaptif pada grafik KMS.
class _WebGrowthChartPainter extends CustomPainter {
  final GrowthChartModel chart;
  final bool isFullscreen;
  final int? selectedPointIndex;

  const _WebGrowthChartPainter(
    this.chart, {
    this.isFullscreen = false,
    this.selectedPointIndex,
  });

  Rect _chartRect(Size size) =>
      computeKmsChartPlotRect(size, isFullscreen: isFullscreen);

  Offset _project(GrowthChartCoordinate point, Rect plot) =>
      projectKmsChartPoint(point, chart.bounds, plot);

  Path _pathFor(List<GrowthChartCoordinate> points, Rect plot) {
    final path = Path();
    if (points.isEmpty) return path;

    final first = _project(points.first, plot);
    path.moveTo(first.dx, first.dy);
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
        ..color = const Color(0xFF94A3B8)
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

  void _drawCurves(Canvas canvas, Rect plot) {
    for (final curve in chart.whoCurves) {
      if (curve.points.length < 2) continue;
      canvas.drawPath(
        _pathFor(curve.points, plot),
        Paint()
          ..color = _curveColor(curve.tone)
          ..style = PaintingStyle.stroke
          ..strokeWidth = curve.tone == 'median'
              ? (isFullscreen ? 2.6 : 2.2)
              : (isFullscreen ? 2.0 : 1.7)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// Menggambar garis pertumbuhan penuh & titik plot adaptif (solid navy + halo putih + latest + active).
  void _drawMeasurements(Canvas canvas, Rect plot) {
    if (chart.points.isEmpty) return;

    final projectedPoints = chart.points
        .map((point) => _project(point, plot))
        .toList(growable: false);
    final metrics = KmsPointVisualMetrics.fromProjectedPoints(
      projectedPoints,
      isFullscreen: isFullscreen,
    );
    final latestIndex = chart.latestPointIndex;
    final visibleIndices = resolveVisibleKmsMarkerIndices(
      projectedPoints,
      latestIndex: latestIndex,
      selectedIndex: selectedPointIndex,
      metrics: metrics,
    );

    // 1. Garis pertumbuhan presisi melewati SELURUH titik pengukuran.
    if (projectedPoints.length > 1) {
      final path = Path()
        ..moveTo(projectedPoints.first.dx, projectedPoints.first.dy);
      for (int i = 1; i < projectedPoints.length; i++) {
        path.lineTo(projectedPoints[i].dx, projectedPoints[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _kChildNavy
          ..style = PaintingStyle.stroke
          ..strokeWidth = metrics.lineWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final whiteHaloPaint = Paint()..color = Colors.white;
    final coreNavyPaint = Paint()..color = _kChildNavy;

    // 2. Titik reguler (solid navy + halo putih tipis).
    for (final index in visibleIndices) {
      if (index == latestIndex || index == selectedPointIndex) continue;
      final offset = projectedPoints[index];
      canvas.drawCircle(
        offset,
        metrics.pointRadius + metrics.haloWidth,
        whiteHaloPaint,
      );
      canvas.drawCircle(offset, metrics.pointRadius, coreNavyPaint);
    }

    // 3. Highlight titik pengukuran terbaru (navy dalam + cincin halo lembut) di atas titik reguler.
    if (latestIndex >= 0 &&
        latestIndex < projectedPoints.length &&
        latestIndex != selectedPointIndex) {
      final latestOffset = projectedPoints[latestIndex];
      final outerHaloRadius = metrics.latestPointRadius + 2.4;

      canvas.drawCircle(
        latestOffset,
        outerHaloRadius,
        Paint()..color = const Color(0x291B2A4A),
      );
      canvas.drawCircle(
        latestOffset,
        outerHaloRadius,
        Paint()
          ..color = const Color(0x591B2A4A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
      canvas.drawCircle(
        latestOffset,
        metrics.latestPointRadius + metrics.latestHaloWidth,
        whiteHaloPaint,
      );
      canvas.drawCircle(
        latestOffset,
        metrics.latestPointRadius,
        Paint()..color = _kChildLatestNavy,
      );
    }

    // 4. Sorotan titik aktif yang sedang di-tap (maroon aksentuasi + halo lembut) di lapisan teratas.
    if (selectedPointIndex != null &&
        selectedPointIndex! >= 0 &&
        selectedPointIndex! < projectedPoints.length) {
      final activeOffset = projectedPoints[selectedPointIndex!];
      final activeOuterRadius = metrics.activePointRadius + 2.8;

      canvas.drawCircle(
        activeOffset,
        activeOuterRadius,
        Paint()..color = const Color(0x2E8F2845),
      );
      canvas.drawCircle(
        activeOffset,
        activeOuterRadius,
        Paint()
          ..color = const Color(0x738F2845)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.drawCircle(
        activeOffset,
        metrics.activePointRadius + 1.4,
        whiteHaloPaint,
      );
      canvas.drawCircle(
        activeOffset,
        metrics.activePointRadius,
        Paint()..color = _kChildActiveMaroon,
      );
    }
  }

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

    // Proteksi tumpuk label sumbu X di layar sempit.
    final double minXLabelGap = isFullscreen ? 26.0 : 24.0;
    double? lastPaintedX;
    for (int i = 0; i < chart.xTicks.length; i++) {
      final tick = chart.xTicks[i];
      final x = _project(
        GrowthChartCoordinate(x: tick.position, y: chart.bounds.bottom),
        plot,
      ).dx;
      final isFirst = i == 0;
      final isLast = i == chart.xTicks.length - 1;

      if (!isFirst &&
          lastPaintedX != null &&
          (x - lastPaintedX).abs() < minXLabelGap) {
        if (!isLast || (x - lastPaintedX).abs() < minXLabelGap * 0.75) {
          continue;
        }
      }

      var label = tick.label;
      if (size.width < 500 && !isFullscreen) {
        label = label.replaceAll(RegExp(r' thn \(\d+\)'), ' thn');
      }
      _paintText(
        canvas,
        label,
        Offset(x, plot.bottom + 10),
        fontSize: isFullscreen ? 10.5 : (chart.xTicks.length > 8 ? 8.5 : 9.2),
        color: const Color(0xFF334155),
        weight: FontWeight.w700,
        align: TextAlign.center,
      );
      lastPaintedX = x;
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
    'normal' => const Color(0xFFDCFCE7),
    'warning' => const Color(0xFFFEF9C3),
    'danger' => const Color(0xFFFEE2E2),
    'overweight' => const Color(0xFFFEF3C7),
    'obese' => const Color(0xFFFFE4E6),
    _ => Colors.transparent,
  };

  Color _curveColor(String tone) => switch (tone) {
    'neutral' => const Color(0xFF475569),
    'green' => const Color(0xFF16A34A),
    'median' => const Color(0xFF15803D),
    'amber' => const Color(0xFFD97706),
    'red' => const Color(0xFFDC2626),
    _ => const Color(0xFF64748B),
  };

  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
    final plot = _chartRect(size);
    final latestIndex = chart.latestPointIndex;

    return List<CustomPainterSemantics>.generate(chart.points.length, (index) {
      final point = chart.points[index];
      final position = _project(point, plot);
      final baseLabel = point.tooltip.isEmpty ? chart.label : point.tooltip;
      final label = index == latestIndex ? 'Terbaru: $baseLabel' : baseLabel;

      return CustomPainterSemantics(
        rect: Rect.fromCircle(center: position, radius: 14),
        properties: SemanticsProperties(
          label: label,
          textDirection: TextDirection.ltr,
        ),
      );
    }, growable: false);
  };

  @override
  bool shouldRepaint(covariant _WebGrowthChartPainter oldDelegate) =>
      oldDelegate.chart != chart ||
      oldDelegate.isFullscreen != isFullscreen ||
      oldDelegate.selectedPointIndex != selectedPointIndex;
}
