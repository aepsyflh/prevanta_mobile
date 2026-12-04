import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_growth_chart_card.dart';
import 'package:prevanta_mobile/shared/models/growth_chart_model.dart';
import 'package:prevanta_mobile/shared/models/kms_chart_point_model.dart';
import 'package:prevanta_mobile/shared/widgets/kms_growth_chart.dart';

GrowthChartModel _buildSampleChart({
  required String key,
  required int pointCount,
  bool isWeightForHeight = false,
}) {
  const double left = 68;
  const double right = 860;
  const double top = 28;
  const double bottom = 318;

  final points = List<GrowthChartCoordinate>.generate(pointCount, (index) {
    final t = pointCount <= 1 ? 0.5 : index / (pointCount - 1);
    final double x = isWeightForHeight
        // Simulasikan segmen rapat usia 3-5 tahun pada grafik BB/TB.
        ? left + (0.45 + 0.50 * t) * (right - left)
        : left + t * (right - left);
    final double y = bottom - (0.15 + 0.70 * t) * (bottom - top);
    final int month = index + 1;

    return GrowthChartCoordinate(
      x: x,
      y: y,
      tooltip:
          '04 Des 2026 • Usia $month bln • ${key.toUpperCase()} • Normal',
      isLatest: index == pointCount - 1,
    );
  }, growable: false);

  return GrowthChartModel(
    key: key,
    label: key.toUpperCase(),
    subLabel: 'Standar WHO',
    description: 'Grafik uji $key',
    chartTitle: 'Grafik Uji ${key.toUpperCase()}',
    standardTag: 'WHO Child Growth Standards',
    gender: 'L',
    genderLabel: 'Anak Laki-Laki',
    xAxisTitle: isWeightForHeight ? 'Panjang/Tinggi (cm)' : 'Umur (Bulan)',
    yAxisTitle: key == 'tb-u' ? 'Tinggi (cm)' : 'Berat (kg)',
    note: 'Catatan uji',
    emptyTitle: 'Belum ada data',
    emptyCopy: 'Kosong',
    bounds: const GrowthChartBounds(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
    ),
    points: points,
    xTicks: const [
      GrowthChartAxisTick(position: 68, label: '0'),
      GrowthChartAxisTick(position: 464, label: '30'),
      GrowthChartAxisTick(position: 860, label: '60'),
    ],
    yTicks: const [
      GrowthChartAxisTick(position: 28, label: '120'),
      GrowthChartAxisTick(position: 173, label: '80'),
      GrowthChartAxisTick(position: 318, label: '45'),
    ],
    xMinorGrid: const [],
    yMinorGrid: const [],
    curvedZones: const [],
    whoCurves: const [],
    legends: const [],
    pointDensity: pointCount >= 40
        ? 'dense'
        : pointCount >= 18
        ? 'medium'
        : 'sparse',
  );
}

void main() {
  group('GrowthChartModel metadata parsing', () {
    test('parses density metrics and explicit isLatest flag from JSON', () {
      final chart = GrowthChartModel.fromJson('bb-tb', {
        'label': 'BB/TB',
        'chartTitle': 'Berat Badan menurut Tinggi Badan',
        'pointDensity': 'dense',
        'pointRadius': 1.6,
        'latestPointRadius': 2.7,
        'hitRadius': 3.8,
        'chartBounds': {'left': 68, 'right': 860, 'top': 28, 'bottom': 318},
        'points': [
          {
            'x': 200,
            'y': 220,
            'tooltip': 'Usia 12 bln • BB 9,1 kg',
            'isLatest': false,
          },
          {
            'x': 520,
            'y': 140,
            'tooltip': 'Usia 60 bln • BB 18,4 kg',
            'isLatest': true,
          },
        ],
      });

      expect(chart.pointDensity, 'dense');
      expect(chart.pointRadius, 1.6);
      expect(chart.latestPointRadius, 2.7);
      expect(chart.hitRadius, 3.8);
      expect(chart.points.length, 2);
      expect(chart.points[0].isLatest, isFalse);
      expect(chart.points[1].isLatest, isTrue);
      expect(chart.latestPointIndex, 1);
    });

    test('falls back safely when legacy JSON omits density fields and isLatest', () {
      final chart = GrowthChartModel.fromJson('tb-u', {
        'label': 'TB/U',
        'points': [
          {'x': 100, 'y': 260, 'tooltip': 'Bulan 1'},
          {'x': 200, 'y': 220, 'tooltip': 'Bulan 2'},
        ],
      });

      expect(chart.pointDensity, 'sparse');
      expect(chart.pointRadius, 3.0);
      expect(chart.latestPointRadius, 4.2);
      expect(chart.hitRadius, 7.0);
      expect(chart.latestPointIndex, 1);
    });
  });

  group('Screen-space density sizing & Opsi 1 visual marker thinning', () {
    test('classifies 9, 24, and 60 points accurately for Compact vs Fullscreen', () {
      final compactPlot = computeKmsChartPlotRect(
        const Size(300, 244),
        isFullscreen: false,
      );
      final fullscreenPlot = computeKmsChartPlotRect(
        const Size(900, 440),
        isFullscreen: true,
      );

      final chart9 = _buildSampleChart(key: 'tb-u', pointCount: 9);
      final chart60Tb = _buildSampleChart(key: 'tb-u', pointCount: 60);
      final chart60BbTb = _buildSampleChart(
        key: 'bb-tb',
        pointCount: 60,
        isWeightForHeight: true,
      );

      final compact9 = chart9.points
          .map((p) => projectKmsChartPoint(p, chart9.bounds, compactPlot))
          .toList();
      final compact60Tb = chart60Tb.points
          .map((p) => projectKmsChartPoint(p, chart60Tb.bounds, compactPlot))
          .toList();
      final compact60BbTb = chart60BbTb.points
          .map((p) => projectKmsChartPoint(p, chart60BbTb.bounds, compactPlot))
          .toList();
      final full60Tb = chart60Tb.points
          .map((p) => projectKmsChartPoint(p, chart60Tb.bounds, fullscreenPlot))
          .toList();
      final full60BbTb = chart60BbTb.points
          .map(
            (p) => projectKmsChartPoint(p, chart60BbTb.bounds, fullscreenPlot),
          )
          .toList();

      expect(
        KmsPointVisualMetrics.fromProjectedPoints(compact9).mode,
        KmsPointDensityMode.sparse,
      );
      expect(
        KmsPointVisualMetrics.fromProjectedPoints(compact60Tb).mode,
        KmsPointDensityMode.ultraDense,
      );
      expect(
        KmsPointVisualMetrics.fromProjectedPoints(compact60BbTb).mode,
        KmsPointDensityMode.ultraDense,
      );
      expect(
        KmsPointVisualMetrics.fromProjectedPoints(
          full60Tb,
          isFullscreen: true,
        ).mode,
        KmsPointDensityMode.medium,
      );
      expect(
        KmsPointVisualMetrics.fromProjectedPoints(
          full60BbTb,
          isFullscreen: true,
        ).mode,
        KmsPointDensityMode.dense,
      );
    });

    test(
      'Opsi 1 thins overlapping markers in Compact ultraDense while preserving first, latest, active, and full tap hit-testing',
      () {
        final compactPlot = computeKmsChartPlotRect(
          const Size(300, 244),
          isFullscreen: false,
        );
        final chart60BbTb = _buildSampleChart(
          key: 'bb-tb',
          pointCount: 60,
          isWeightForHeight: true,
        );
        final projected = chart60BbTb.points
            .map((p) => projectKmsChartPoint(p, chart60BbTb.bounds, compactPlot))
            .toList(growable: false);

        final compactMetrics = KmsPointVisualMetrics.fromProjectedPoints(
          projected,
          isFullscreen: false,
        );
        expect(compactMetrics.applyMarkerThinning, isTrue);

        const int selectedMidIndex = 27;
        final visibleCompact = resolveVisibleKmsMarkerIndices(
          projected,
          latestIndex: 59,
          selectedIndex: selectedMidIndex,
          metrics: compactMetrics,
        );

        expect(visibleCompact.length, lessThan(60));
        expect(visibleCompact, contains(0));
        expect(visibleCompact, contains(59));
        expect(visibleCompact, contains(selectedMidIndex));

        // Seluruh 60 titik tetap dapat disentuh (termasuk yang tidak digambar titiknya).
        final hitIndex = findNearestKmsPointIndex(
          projected[selectedMidIndex],
          projected,
          maxHitRadius: 24.0,
        );
        expect(hitIndex, selectedMidIndex);

        // Di mode Fullscreen seluruh 60 titik tampil utuh tanpa thinning.
        final fullPlot = computeKmsChartPlotRect(
          const Size(900, 440),
          isFullscreen: true,
        );
        final projectedFull = chart60BbTb.points
            .map((p) => projectKmsChartPoint(p, chart60BbTb.bounds, fullPlot))
            .toList(growable: false);
        final fullMetrics = KmsPointVisualMetrics.fromProjectedPoints(
          projectedFull,
          isFullscreen: true,
        );
        final visibleFull = resolveVisibleKmsMarkerIndices(
          projectedFull,
          latestIndex: 59,
          metrics: fullMetrics,
        );
        expect(visibleFull.length, 60);
      },
    );
  });

  group('KaderGrowthChartCard widget interactions (Compact & Fullscreen)', () {
    testWidgets(
      'supports tap-to-inspect tooltip, Terbaru badge, dismiss, tab reset, and Fullscreen modal',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        String activeKey = 'tb-u';
        final charts = {
          'tb-u': _buildSampleChart(key: 'tb-u', pointCount: 60),
          'bb-u': _buildSampleChart(key: 'bb-u', pointCount: 60),
          'bb-tb': _buildSampleChart(
            key: 'bb-tb',
            pointCount: 60,
            isWeightForHeight: true,
          ),
        };

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: KaderGrowthChartCard(
                      activeChartKey: activeKey,
                      onChartTabChanged: (key) {
                        setState(() => activeKey = key);
                      },
                      charts: charts,
                      childName: 'Muhammad Rayyan Al Fatih',
                      statusTerkini: 'Normal',
                      zScoreTerkini: -0.18,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('kms_floating_tooltip')), findsNothing);
        expect(find.text('Titik Pengukuran'), findsOneWidget);

        // Hitung posisi layar titik terbaru (titik ke-60) di Compact Card lalu ketuk.
        final customPaintFinder = find.descendant(
          of: find.byType(KaderGrowthChartCard),
          matching: find.byType(CustomPaint),
        );
        final Rect canvasRect = tester.getRect(customPaintFinder.first);
        final plotRect = computeKmsChartPlotRect(
          canvasRect.size,
          isFullscreen: false,
        );
        final latestChart = charts['tb-u']!;
        final latestLocal = projectKmsChartPoint(
          latestChart.points.last,
          latestChart.bounds,
          plotRect,
        );

        await tester.tapAt(canvasRect.topLeft + latestLocal);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('kms_floating_tooltip')),
          findsOneWidget,
        );
        expect(find.text('Terbaru'), findsOneWidget);
        expect(
          find.textContaining('Usia 60 bln • TB-U • Normal'),
          findsOneWidget,
        );

        // Tutup tooltip lewat tombol close.
        await tester.tap(find.byKey(const ValueKey('kms_tooltip_close_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('kms_floating_tooltip')), findsNothing);

        // Tap lagi lalu pindah tab ke Gizi (BB/TB) -> tooltip otomatis ter-reset.
        await tester.tapAt(canvasRect.topLeft + latestLocal);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('kms_floating_tooltip')),
          findsOneWidget,
        );

        await tester.tap(find.text('Gizi (BB/TB)'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('kms_floating_tooltip')), findsNothing);

        // Buka Fullscreen modal melalui tombol Perbesar.
        await tester.tap(find.text('Perbesar'));
        await tester.pumpAndSettle();
        expect(find.byType(InteractiveViewer), findsOneWidget);
        expect(
          find.text('Cubit untuk zoom, geser, atau ketuk titik untuk detail'),
          findsOneWidget,
        );
      },
    );
  });

  group('KmsGrowthChartCard legacy fallback widget', () {
    testWidgets('renders dense 60-point fallback chart and shows tooltip on tap', (
      tester,
    ) async {
      final points = List<KmsChartPointModel>.generate(
        60,
        (i) => KmsChartPointModel(
          x: (i + 1).toDouble(),
          y: -0.5 + (i * 0.01),
          labelX: '${i + 1} Bln',
          calloutTitle: 'TB ${(52 + i * 0.9).toStringAsFixed(1)} cm',
          calloutSub: 'Normal',
        ),
        growable: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: KmsGrowthChartCard(
                namaPanggilan: 'Rayyan',
                activeChartKey: 'tb-u',
                onChartTabChanged: (_) {},
                charts: {'tb-u': points, 'bb-u': points, 'bb-tb': points},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('kms_fallback_tooltip')), findsNothing);

      final customPaintFinder = find.descendant(
        of: find.byType(KmsGrowthChartCard),
        matching: find.byType(CustomPaint),
      );
      final Rect rect = tester.getRect(customPaintFinder.first);
      // Ketuk di sekitar titik terakhir (kanan plot).
      await tester.tapAt(Offset(rect.right - 16, rect.center.dy));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('kms_fallback_tooltip')),
        findsOneWidget,
      );
      expect(find.text('Terbaru'), findsOneWidget);
    });
  });
}
