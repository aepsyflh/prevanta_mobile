import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prevanta_mobile/features/auth/screens/login.dart';
import 'package:prevanta_mobile/features/auth/screens/register.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/service/anakku_service.dart';
import 'package:prevanta_mobile/features/orang_tua/service/kms_service.dart';
import 'package:prevanta_mobile/features/orang_tua/service/riwayat_service.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/anakku_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengujian Non-Fungsional: Kemudahan Penggunaan (Usability Testing) — Prevanta Mobile
/// Skenario USA-01 & USA-02:
/// - USA-01a: Responsivitas tampilan Login & Register pada layar kecil (360x640) & standar (390x844)
/// - USA-01b: Kejelasan pesan validasi kesalahan pada form Login
/// - USA-02a: Tidak ada fallback data dummy fiktif saat offline/error atau saat anak belum didaftarkan kader
/// - USA-02b: Konsistensi validasi No. HP di RegisterPage dengan aturan backend (8-13 digit angka)
void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('USA-01 & USA-02: Usability Testing Prevanta Mobile', () {
    testWidgets(
        'USA-01a: LoginPage & RegisterPage responsif tanpa overflow di layar HP (360x640, 390x844)',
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
            'USA-01a GAGAL (Layout Overflow): Ditemukan ${overflowErrors.length} kejadian RenderFlex overflow.',
      );
    });

    testWidgets(
        'USA-01b: Form LoginPage menampilkan pesan validasi bahasa Indonesia yang jelas',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pump();

      // Submit kosong
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      // Input email tanpa '@'
      await tester.enterText(
        find.byType(TextFormField).first,
        'emailtidakvalid',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.text('Format email tidak valid'), findsOneWidget);
    });

    test(
        'USA-02a: AnakkuService, KmsService, & RiwayatService tidak mengembalikan data dummy saat gagal koneksi atau anak belum terdaftar',
        () async {
      SharedPreferences.setMockInitialValues({});
      AuthService.currentToken = 'test-token';
      addTearDown(() {
        AuthService.currentToken = null;
      });

      // 1. Gagal koneksi / server error (500) -> tidak boleh jatuh ke data dummy
      final anakkuErrorService = AnakkuService(
        httpClient: MockClient(
          (_) async => http.Response('{"message":"Server error"}', 500),
        ),
      );
      final errorResult = await anakkuErrorService.getDashboardData();
      expect(errorResult.isSuccess, isFalse);
      expect(errorResult.data, isNull);
      expect(errorResult.errorMessage, isNotEmpty);

      // 2. Koneksi putus (exception) -> mengembalikan pesan error, bukan dummy
      final anakkuOfflineService = AnakkuService(
        httpClient: MockClient((_) async => throw Exception('No internet')),
      );
      final offlineResult = await anakkuOfflineService.getDashboardData();
      expect(offlineResult.isSuccess, isFalse);
      expect(offlineResult.data, isNull);
      expect(offlineResult.errorMessage, contains('Tidak dapat terhubung'));

      // 3. Sesi habis (401) -> flag isUnauthorized aktif
      final anakkuUnauthService = AnakkuService(
        httpClient: MockClient(
          (_) async => http.Response('{"message":"Unauthenticated."}', 401),
        ),
      );
      final unauthResult = await anakkuUnauthService.getDashboardData();
      expect(unauthResult.isSuccess, isFalse);
      expect(unauthResult.isUnauthorized, isTrue);

      // 4. Server 200 OK tetapi anak belum didaftarkan kader (anak_list kosong)
      final anakkuEmptyChildService = AnakkuService(
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': {
                'posyandu_nama': 'Posyandu Melati',
                'notif_count': 0,
                'sapaan_keluarga': 'Ibu Siti!',
                'agenda_list': [],
                'anak_list': [],
                'edukasi_terbaru': [],
              },
            }),
            200,
          ),
        ),
      );
      final emptyChildResult = await anakkuEmptyChildService.getDashboardData();
      expect(emptyChildResult.isSuccess, isTrue);
      expect(emptyChildResult.data!.anakList, isEmpty);
      expect(emptyChildResult.data!.sapaanKeluarga, 'Ibu Siti!');

      // 5. KmsService & RiwayatService mengembalikan null saat offline/error
      final kmsErrorService = KmsService(
        httpClient: MockClient((_) async => throw Exception('Offline')),
      );
      expect(await kmsErrorService.getKmsData(balitaId: 1), isNull);

      final riwayatErrorService = RiwayatService(
        httpClient: MockClient((_) async => throw Exception('Offline')),
      );
      expect(await riwayatErrorService.getRiwayat(), isNull);
    });

    testWidgets(
        'USA-02a (UI): EmptyAnakCard & OrtuErrorStateView menampilkan panduan jelas untuk orang tua',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      bool refreshed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: EmptyAnakCard(onRefresh: () => refreshed = true),
            ),
          ),
        ),
      );

      expect(find.text('Belum Ada Anak Terdaftar'), findsOneWidget);
      expect(find.textContaining('kader Posyandu'), findsOneWidget);
      await tester.tap(find.text('Muat Ulang Data'));
      expect(refreshed, isTrue);

      bool retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrtuErrorStateView(
              title: 'Dashboard Belum Dapat Dimuat',
              message: 'Periksa koneksi internet Anda lalu coba lagi.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Dashboard Belum Dapat Dimuat'), findsOneWidget);
      await tester.tap(find.text('Coba Lagi'));
      expect(retried, isTrue);
    });

    testWidgets(
        'USA-02b: Validasi No. HP di RegisterPage menolak huruf/digit terlalu pendek seperti backend',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
      await tester.pump();

      // Field ke-3 adalah No. HP (index 2: Nama, NIK, No. HP, Email)
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(2), 'abc12');
      final submitButton = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();

      // Seharusnya muncul pesan error format No. HP (8-13 digit angka)
      final hasPhoneFormatError =
          find.textContaining('digit').evaluate().any(
                (e) => e.widget.toString().contains('HP'),
              ) ||
          find.textContaining('No. HP').evaluate().any(
                (e) => e.widget.toString().contains('8 sampai 13'),
              );

      expect(
        hasPhoneFormatError,
        isTrue,
        reason:
            'USA-02b GAGAL (Konsistensi Validasi): RegisterPage tidak menampilkan pesan validasi 8-13 digit untuk No. HP.',
      );
    });
  });
}
