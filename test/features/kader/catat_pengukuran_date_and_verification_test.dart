import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/features/kader/models/pengukuran_options.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/screens/catat_pengukuran.dart';
import 'package:prevanta_mobile/features/kader/screens/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/service/pengukuran_form_service.dart';
import 'package:prevanta_mobile/features/kader/service/profil_balita_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/kms_model.dart';

class _FakePengukuranFormService extends PengukuranFormService {
  final PengukuranOptions options;
  String? submittedDate;
  String? submittedBerat;
  int? submittedImunisasiId;

  _FakePengukuranFormService(this.options);

  @override
  Future<PengukuranOptions> getOptions(int balitaId) async => options;

  @override
  Future<String> simpan({
    required int balitaId,
    required String tanggalPengukuran,
    required String berat,
    required String tinggi,
    required String lila,
    required String lingkarKepala,
    required int? imunisasiId,
    required int? vitaminId,
  }) async {
    submittedDate = tanggalPengukuran;
    submittedBerat = berat;
    submittedImunisasiId = imunisasiId;
    return 'Pengukuran berhasil disimpan.';
  }
}

class _FakeUnverifiedProfilService extends ProfilBalitaService {
  @override
  Future<ProfilBalita> getProfil(
    int balitaId, {
    int pengukuranPage = 1,
    int pengukuranPerPage = 5,
    int riwayatLayananPage = 1,
    int riwayatLayananPerPage = 5,
  }) async {
    return ProfilBalita(
      id: balitaId,
      kode: 'BLT-003',
      nama: 'Arka Putra Pratama',
      nik: '3512010809260003',
      jenisKelamin: 'L',
      tanggalLahir: '04 Sep 2026',
      usiaBulan: 3,
      orangTua: 'Siti Aminah',
      hubunganOrangTua: 'Ibu',
      domisili: 'Desa Sukamaju',
      posyandu: 'Posyandu Jambu 77',
      latestPengukuran: const RiwayatPengukuran(
        usiaBulan: 3,
        tanggal: '04 Des 2026',
        terverifikasi: false,
        tinggi: 65.0,
        berat: 7.2,
        lila: 14.0,
        lingkarKepala: 41.0,
        zScore: 0.1,
        status: 'normal',
      ),
      pengukuran: const [
        RiwayatPengukuran(
          usiaBulan: 3,
          tanggal: '04 Des 2026',
          terverifikasi: false,
          tinggi: 65.0,
          berat: 7.2,
          lila: 14.0,
          lingkarKepala: 41.0,
          zScore: 0.1,
          status: 'normal',
        ),
        RiwayatPengukuran(
          usiaBulan: 2,
          tanggal: '04 Nov 2026',
          terverifikasi: true,
          tinggi: 60.0,
          berat: 6.1,
          lila: 13.5,
          lingkarKepala: 39.5,
          zScore: -0.2,
          status: 'normal',
        ),
      ],
      riwayatLayanan: const [],
    );
  }
}

ProfilBalita _sampleProfil() => ProfilBalita(
  id: 3,
  kode: 'BLT-003',
  nama: 'Arka Putra Pratama',
  nik: '3512010809260003',
  jenisKelamin: 'L',
  tanggalLahir: '04 Sep 2026',
  usiaBulan: 3,
  orangTua: 'Siti Aminah',
  hubunganOrangTua: 'Ibu',
  domisili: 'Desa Sukamaju',
  posyandu: 'Posyandu Jambu 77',
  pengukuran: const [],
  riwayatLayanan: const [],
);

void main() {
  group('CatatPengukuranPage — Pemilih Tanggal Pengukuran', () {
    testWidgets(
      'Menampilkan tanggal pengukuran, memblokir bulan yang sudah tercatat, lalu mengaktifkan simpan saat kader memilih bulan sebelumnya',
      (tester) async {
        tester.view.physicalSize = const Size(430, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final fakeService = _FakePengukuranFormService(
          PengukuranOptions.fromJson({
            'imunisasi': [
              {'id': 1, 'nama_imunisasi': 'BCG'},
            ],
            'vitamin': [
              {'id': 2, 'nama_vitamin': 'Vitamin A Biru'},
            ],
            'batas': const <String, dynamic>{},
            'tanggal_pengukuran': '2026-12-04',
            'tanggal_minimal': '2026-09-04',
            'tanggal_maksimal': '2026-12-04',
            'bulan_tercatat': ['2026-12'],
            'sudah_diukur_bulan_ini': true,
          }),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: CatatPengukuranPage(
              profil: _sampleProfil(),
              service: fakeService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tanggal default tampil dan bulan Desember 2026 terdeteksi sudah tercatat
        expect(find.text('Tanggal Pengukuran *'), findsOneWidget);
        expect(find.text('04 Desember 2026'), findsOneWidget);

        // Tombol simpan nonaktif saat bulan Desember terpilih
        final disabledButton = tester.widget<FilledButton>(
          find.byType(FilledButton),
        );
        expect(disabledButton.onPressed, isNull);

        // Gulir ke bawah untuk memastikan peringatan bulan tercatat tampil
        await tester.scrollUntilVisible(
          find.textContaining(
            'Pengukuran balita pada bulan Desember 2026 sudah tercatat',
          ),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.textContaining(
            'Pengukuran balita pada bulan Desember 2026 sudah tercatat',
          ),
          findsOneWidget,
        );

        // Kembali ke atas lalu ketuk pemilih tanggal dan pindah ke November 2026 -> tanggal 15
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('tanggal_pengukuran_picker')),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('tanggal_pengukuran_picker')));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();

        // Tanggal berubah ke 15 November 2026 dan tombol simpan aktif
        expect(find.text('15 November 2026'), findsOneWidget);
        final enabledButton = tester.widget<FilledButton>(
          find.byType(FilledButton),
        );
        expect(enabledButton.onPressed, isNotNull);

        // Isi semua field antropometri lalu simpan
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), '6.4');
        await tester.enterText(fields.at(1), '61.2');
        await tester.scrollUntilVisible(
          find.text('Lingkar Kepala (LK)'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.enterText(fields.at(2), '13.5');
        await tester.enterText(fields.at(3), '39.8');

        await tester.scrollUntilVisible(
          find.textContaining(
            'hasil akan tampil setelah diverifikasi oleh Bidan',
          ),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.textContaining(
            'hasil akan tampil setelah diverifikasi oleh Bidan',
          ),
          findsOneWidget,
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        expect(fakeService.submittedDate, '2026-11-15');
        expect(fakeService.submittedBerat, '6.4');
      },
    );
  });

  group('Filter Verifikasi KMS pada Orang Tua & Profil Balita', () {
    test('KmsPageModel menolak pengukuran yang belum terverifikasi', () {
      final model = KmsPageModel.fromJson({
        'data': {
          'id': 3,
          'nama': 'Arka Putra Pratama',
          'jenis_kelamin': 'L',
          'pengukuran_terakhir': {
            'id': 99,
            'tanggal': '04 Des 2026',
            'usia_label': 'Usia 3 Bulan',
            'is_verified': false,
            'tinggi_badan': 65.0,
            'berat_badan': 7.2,
            'lila': 14.0,
            'lingkar_kepala': 41.0,
            'status_pertumbuhan': 'Normal',
          },
          'riwayat_pengukuran': [
            {
              'id': 99,
              'tanggal': '04 Des 2026',
              'usia_label': 'Usia 3 Bulan',
              'is_verified': false,
              'tinggi_badan': 65.0,
              'berat_badan': 7.2,
              'lila': 14.0,
              'lingkar_kepala': 41.0,
              'status_pertumbuhan': 'Normal',
            },
            {
              'id': 98,
              'tanggal': '04 Nov 2026',
              'usia_label': 'Usia 2 Bulan',
              'is_verified': true,
              'tinggi_badan': 60.0,
              'berat_badan': 6.1,
              'lila': 13.5,
              'lingkar_kepala': 39.5,
              'status_pertumbuhan': 'Normal',
            },
          ],
          'imunisasi_vitamin': [],
          'charts': {},
        },
      });

      expect(model.pengukuranTerakhir, isNull);
      expect(model.riwayatPengukuran.length, 1);
      expect(model.riwayatPengukuran.first.tanggal, '04 Nov 2026');
    });

    testWidgets(
      'KaderProfilBalitaPage tidak menampilkan latestPengukuran yang belum diverifikasi',
      (tester) async {
        tester.view.physicalSize = const Size(640, 1100);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: KaderProfilBalitaPage(
              initialBalitaId: 3,
              service: _FakeUnverifiedProfilService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Timbangan (1)'), findsOneWidget);
        expect(find.textContaining('04 Nov 2026'), findsWidgets);
        expect(find.textContaining('04 Des 2026'), findsNothing);
      },
    );
  });
}
