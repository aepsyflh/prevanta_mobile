import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';

/// Pengujian Non-Fungsional: Kinerja (Performance Testing) — Prevanta Mobile
/// Skenario PERF-05:
/// - PERF-05a: Waktu render awal halaman Login & Register (< 1000 ms)
/// - PERF-05b: Konfigurasi HTTP timeout pada service utama & kesiapan cache lokal SQLite
void main() {
  group('PERF-05: Performance Testing Prevanta Mobile', () {
    testWidgets('PERF-05a: LoginPage render awal di bawah 1000 ms',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final swLogin = Stopwatch()..start();
      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pump();
      swLogin.stop();

      expect(
        swLogin.elapsedMilliseconds,
        lessThan(1000),
        reason: 'Render awal LoginPage (${swLogin.elapsedMilliseconds} ms) melebihi 1000 ms.',
      );
    });

    test('PERF-05b: Seluruh HTTP service wajib memiliki timeout & local_database.dart terimplementasi', () {
      final serviceFiles = [
        'lib/features/auth/service/auth_service.dart',
        'lib/shared/service/dashboard_service.dart',
        'lib/features/kader/service/monitoring_service.dart',
        'lib/features/bidan/service/bidan_service.dart',
      ];

      final servicesWithoutTimeout = <String>[];
      for (final path in serviceFiles) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'File $path tidak ditemukan.');
        final content = file.readAsStringSync();
        if (content.contains('http.get(') || content.contains('http.post(')) {
          // Cek apakah ada request http yang tidak diikuti .timeout(
          final hasTimeout = content.contains('.timeout(');
          if (!hasTimeout) {
            servicesWithoutTimeout.add(path);
          }
        }
      }

      final localDbFile = File('lib/core/database/local_database.dart');
      final localDbSize = localDbFile.existsSync() ? localDbFile.lengthSync() : 0;

      expect(
        servicesWithoutTimeout.isEmpty && localDbSize > 0,
        isTrue,
        reason:
            'PERF-05b GAGAL: Service tanpa HTTP timeout: ${servicesWithoutTimeout.join(', ')}; '
            'ukuran lib/core/database/local_database.dart = $localDbSize byte (belum diimplementasikan meski sqflite terpasang).',
      );
    });
  });
}
