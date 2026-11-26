import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/auth/screens/register.dart';
import 'package:prevanta_mobile/features/orang_tua/service/anakku_service.dart';

/// Pengujian Non-Fungsional: Kemudahan Penggunaan (Usability Testing) — Prevanta Mobile
/// Skenario USA-01 & USA-02:
/// - USA-01a: Responsivitas tampilan Login & Register pada layar kecil (360x640), standar (390x844), dan textScale 1.3x
/// - USA-01b: Kejelasan pesan validasi kesalahan pada form Login & Register
/// - USA-02a: Deteksi fallback data dummy diam-diam pada AnakkuService saat offline/gagal koneksi
/// - USA-02b: Konsistensi validasi No. HP di RegisterPage dengan aturan backend (8-13 digit angka)
void main() {
  group('USA-01 & USA-02: Usability Testing Prevanta Mobile', () {
    testWidgets('USA-01a: LoginPage & RegisterPage responsif tanpa overflow di layar HP (360x640, 390x844)',
        (WidgetTester tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details);

      try {
        for (final size in [const Size(360, 640), const Size(390, 844)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(const MaterialApp(home: LoginPage()));
          await tester.pump();

          await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
          await tester.pump();
        }
      } finally {
        FlutterError.onError = oldHandler;
        tester.view.reset();
      }

      final overflowErrors = errors
          .where((e) => e.exceptionAsString().contains('overflowed'))
          .toList();
      expect(
        overflowErrors,
        isEmpty,
        reason:
            'USA-01a GAGAL (Layout Overflow): Ditemukan ${overflowErrors.length} kejadian RenderFlex overflow '
            'pada DropdownButtonFormField di RegisterPage (lib/features/auth/screens/register.dart baris 498 & 538) '
            'karena properti isExpanded: true belum diaktifkan.',
      );
    });

    testWidgets('USA-01b: Form LoginPage menampilkan pesan validasi bahasa Indonesia yang jelas',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pump();

      // Submit kosong
      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      // Input email tanpa '@'
      await tester.enterText(find.byType(TextFormField).first, 'emailtidakvalid');
      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Format email tidak valid'), findsOneWidget);
    });

    test('USA-02a: AnakkuService tidak boleh mengembalikan data medis dummy diam-diam tanpa indikator offline', () {
      final service = AnakkuService();
      final dummy = service.getDummyFigmaData();

      // Memverifikasi apakah fallback berisi data dummy pasien palsu ("Kenzo Al-Ghifari")
      final containsHardcodedMedicalDummy = dummy.anakList.any(
        (anak) => anak.nama.contains('Kenzo') || anak.nik == '3512011409240003',
      );

      expect(
        containsHardcodedMedicalDummy,
        isFalse,
        reason:
            'USA-02a GAGAL (Usability Medis): AnakkuService.getDashboardData() memanggil getDummyFigmaData() secara '
            'diam-diam saat gagal koneksi, menampilkan data fiktif ("${dummy.sapaanKeluarga}", anak "${dummy.anakList.first.nama}", '
            'Z-Score ${dummy.anakList.first.zScoreFootnote}) tanpa banner status offline/error kepada orang tua.',
      );
    });

    testWidgets('USA-02b: Validasi No. HP di RegisterPage menolak huruf/digit terlalu pendek seperti backend',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
      await tester.pump();

      // Field ke-4 adalah No. HP (index 3: Nama, NIK, Email, No. HP)
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(3), 'abc12');
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pump();

      // Seharusnya muncul pesan error format No. HP (8-13 digit angka)
      final hasPhoneFormatError =
          find.textContaining('digit').evaluate().any((e) => e.widget.toString().contains('HP')) ||
          find.textContaining('No. HP harus').evaluate().isNotEmpty;

      expect(
        hasPhoneFormatError,
        isTrue,
        reason:
            'USA-02b GAGAL (Konsistensi Validasi): RegisterPage menerima No. HP tidak valid ("abc12") lolos validasi klien '
            'karena hanya memeriksa tidak kosong, tidak selaras dengan backend (digits_between:8,13).',
      );
    });
  });
}
