import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/bidan/models/balita_verifikasi.dart';
import 'package:prevanta_mobile/features/bidan/models/pemeriksaan_bidan.dart';
import 'package:prevanta_mobile/features/bidan/service/bidan_service.dart';
import 'package:prevanta_mobile/features/bidan/widgets/pemeriksaan_sheet.dart';

BalitaVerifikasi _sampleBalita({int pengukuranId = 42}) {
  return BalitaVerifikasi(
    id: '10',
    nama: 'Arka Putra Pratama',
    namaIbu: 'Siti Aminah',
    nik: '3512010809260003',
    umurBulan: 3,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '04 Okt 2026',
    pbTb: 54.5,
    bb: 4.38,
    lila: 11.7,
    zScore: -0.10,
    status: StatusGizi.normal,
    sudahSah: false,
    pengukuranId: pengukuranId,
  );
}

void main() {
  tearDown(() {
    AuthService.currentToken = null;
    AuthService.currentUser = null;
    BidanService().setBalitaListForTesting(const []);
  });

  group('PemeriksaanSheet & Dialog Konfirmasi Penolakan Bidan', () {
    testWidgets(
      'merender tombol tutup (x), Tolak, dan Sahkan Data tanpa overflow di layar 360dp',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        PemeriksaanSheetResult? result;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    result = await showPemeriksaanSheet(
                      context,
                      _sampleBalita(),
                    );
                  },
                  child: const Text('Buka Sheet'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Buka Sheet'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('btn_close_pemeriksaan_sheet')), findsOneWidget);
        expect(find.byKey(const Key('btn_tolak_pengukuran')), findsOneWidget);
        expect(find.byKey(const Key('btn_sahkan_data')), findsOneWidget);
        expect(find.text('Tolak'), findsOneWidget);
        expect(find.text('Sahkan Data'), findsOneWidget);

        // Tap tombol Tolak -> muncul dialog konfirmasi
        await tester.tap(find.byKey(const Key('btn_tolak_pengukuran')));
        await tester.pumpAndSettle();

        expect(find.text('Tolak dan hapus pengukuran ini?'), findsOneWidget);
        expect(find.textContaining('Arka Putra Pratama'), findsWidgets);

        // Tap Batal -> dialog tertutup, sheet tetap terbuka
        await tester.tap(find.byKey(const Key('btn_batal_tolak_dialog')));
        await tester.pumpAndSettle();

        expect(find.text('Tolak dan hapus pengukuran ini?'), findsNothing);
        expect(find.byKey(const Key('btn_tolak_pengukuran')), findsOneWidget);
        expect(result, isNull);

        // Tap Tolak lagi lalu Ya, Tolak -> mengembalikan PemeriksaanAksi.tolak
        await tester.tap(find.byKey(const Key('btn_tolak_pengukuran')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('btn_konfirmasi_tolak_dialog')));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.aksi, PemeriksaanAksi.tolak);
        expect(result!.data, isNull);
      },
    );
  });

  group('BidanService.tolakPengukuran', () {
    test('menghapus item dari daftar lokal saat server mengembalikan 200 OK',
        () async {
      AuthService.currentToken = 'test-bidan-token';
      final service = BidanService();
      service.setBalitaListForTesting([
        _sampleBalita(pengukuranId: 42),
        _sampleBalita(pengukuranId: 43),
      ]);

      String? capturedMethod;
      String? capturedPath;

      final mockClient = MockClient((request) async {
        capturedMethod = request.method;
        capturedPath = request.url.path;
        return http.Response(
          jsonEncode({
            'success': true,
            'message':
                'Pengukuran Arka Putra Pratama ditolak dan dihapus. Kader dapat melakukan pengukuran ulang.',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final res = await service.tolakPengukuran(
        pengukuranId: 42,
        httpClient: mockClient,
      );

      expect(res.success, isTrue);
      expect(capturedMethod, 'DELETE');
      expect(capturedPath, endsWith('/api/bidan/verifikasi/42'));
      expect(service.allBalita.length, 1);
      expect(service.allBalita.first.pengukuranId, 43);
    });

    test('mempertahankan item dan meneruskan pesan error saat server 422',
        () async {
      AuthService.currentToken = 'test-bidan-token';
      final service = BidanService();
      service.setBalitaListForTesting([_sampleBalita(pengukuranId: 42)]);

      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'message':
                'Pengukuran yang sudah terverifikasi tidak dapat ditolak.',
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final res = await service.tolakPengukuran(
        pengukuranId: 42,
        httpClient: mockClient,
      );

      expect(res.success, isFalse);
      expect(res.statusCode, 422);
      expect(
        res.message,
        'Pengukuran yang sudah terverifikasi tidak dapat ditolak.',
      );
      expect(service.allBalita.length, 1);
    });
  });
}
