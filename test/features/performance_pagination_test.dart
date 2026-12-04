import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/screens/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/service/monitoring_service.dart';
import 'package:prevanta_mobile/features/kader/service/profil_balita_service.dart';
import 'package:prevanta_mobile/features/orang_tua/models/riwayat_model.dart';
import 'package:prevanta_mobile/features/orang_tua/screens/riwayat.dart';
import 'package:prevanta_mobile/features/orang_tua/service/riwayat_service.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/riwayat_widgets.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';
import 'package:prevanta_mobile/shared/screens/monitoring_balita_screen.dart';
import 'package:prevanta_mobile/shared/widgets/prevanta_pagination_bar.dart';

class _FakeRiwayatService extends RiwayatService {
  final int totalPengukuran;
  final int totalImunisasi;
  final List<int> requestedPages = [];

  _FakeRiwayatService({
    this.totalPengukuran = 60,
    this.totalImunisasi = 13,
  });

  @override
  Future<RiwayatDashboardModel?> getRiwayat({
    int? anakId,
    int page = 1,
    int perPage = 10,
    int imunisasiPage = 1,
    int imunisasiPerPage = 10,
  }) async {
    requestedPages.add(page);

    final startMonth = totalPengukuran - ((page - 1) * perPage);
    final count = startMonth <= 0
        ? 0
        : (startMonth >= perPage ? perPage : startMonth);

    final pengukuran = List.generate(count, (index) {
      final usia = startMonth - index;
      return PemeriksaanModel(
        usiaBulan: usia,
        judul: 'Pemeriksaan Usia $usia Bulan',
        tanggalLokasi: '04 Des 2026 • Posyandu Terpadu',
        verifikator: 'Bidan Mawar',
        terbaru: page == 1 && index == 0,
        tb: const MetrikModel(
          nilai: 110.2,
          unit: 'cm',
          footerLabel: 'Z-Score TB/U',
          footerNilai: '0.05 SD',
          badge: 'Normal',
          level: 'ok',
          ringkas: '0.05 SD',
        ),
        bb: const MetrikModel(
          nilai: 18.73,
          digits: 2,
          unit: 'kg',
          footerLabel: 'Status BB',
          footerNilai: 'Gizi Baik / Normal',
          badge: 'Gizi Baik / Normal',
          level: 'ok',
          ringkas: 'Normal',
        ),
        lila: const MetrikModel(
          nilai: 17.2,
          unit: 'cm',
          footerLabel: 'Status LiLA',
          footerNilai: 'Hijau',
          badge: 'Normal / Ideal',
          level: 'ok',
          ringkas: 'Hijau',
        ),
        lk: const MetrikModel(
          nilai: 51.0,
          unit: 'cm',
          footerLabel: 'Klasifikasi',
          footerNilai: 'Ideal',
          badge: 'Normosefali',
          level: 'ok',
          ringkas: 'Normal',
        ),
      );
    });

    final imStart = ((imunisasiPage - 1) * imunisasiPerPage) + 1;
    final imRemaining = totalImunisasi - ((imunisasiPage - 1) * imunisasiPerPage);
    final imCount = imRemaining <= 0
        ? 0
        : (imRemaining >= imunisasiPerPage ? imunisasiPerPage : imRemaining);

    final imunisasi = List.generate(imCount, (index) {
      final no = imStart + index;
      return ImunisasiModel(
        nama: 'Vaksin Ke-$no',
        keterangan: 'Imunisasi rutin',
        jenis: JenisImunisasi.vaksin,
        tanggal: '04 Des 2026',
        usiaLabel: 'Usia $no Bulan',
        petugas: 'Kader Sari',
        jabatan: 'Kader Posyandu',
      );
    });

    final anak = const AnakRingkasModel(
      id: 1,
      nama: 'Muhammad Rayyan Al Fatih',
      nik: '3512011205210001',
      usiaLabel: '60 Bulan',
      jenisKelaminLabel: 'Laki-laki',
      infoPosyandu: 'Posyandu Terpadu • Data tersinkronisasi KMS',
    );

    final pengLastPage =
        totalPengukuran == 0 ? 1 : ((totalPengukuran + perPage - 1) ~/ perPage);
    final imLastPage = totalImunisasi == 0
        ? 1
        : ((totalImunisasi + imunisasiPerPage - 1) ~/ imunisasiPerPage);

    return RiwayatDashboardModel(
      posyanduNama: 'Posyandu Terpadu Prevanta',
      notifCount: 2,
      statusPendampingan: 'Normal',
      anakAktif: anak,
      daftarAnak: [anak],
      pengukuran: pengukuran,
      pengukuranMeta: RiwayatPaginationMeta(
        currentPage: page,
        lastPage: pengLastPage,
        perPage: perPage,
        total: totalPengukuran,
        from: count > 0 ? ((page - 1) * perPage) + 1 : 0,
        to: count > 0 ? ((page - 1) * perPage) + count : 0,
      ),
      imunisasi: imunisasi,
      imunisasiMeta: RiwayatPaginationMeta(
        currentPage: imunisasiPage,
        lastPage: imLastPage,
        perPage: imunisasiPerPage,
        total: totalImunisasi,
        from: imCount > 0 ? imStart : 0,
        to: imCount > 0 ? imStart + imCount - 1 : 0,
      ),
      diperbaruiLabel: '04 Desember 2026',
    );
  }
}

class _FakeMonitoringService extends MonitoringService {
  final int totalBalita;
  final List<int> requestedPages = [];
  final List<int> requestedPerPages = [];

  _FakeMonitoringService({this.totalBalita = 25});

  @override
  Future<MonitoringPage> getMonitoringBalita({
    int page = 1,
    int perPage = 10,
    String? search,
    String? gender,
    String? status,
    String? role,
  }) async {
    requestedPages.add(page);
    requestedPerPages.add(perPage);

    final start = (page - 1) * perPage;
    final remaining = totalBalita - start;
    final count = remaining <= 0 ? 0 : (remaining >= perPage ? perPage : remaining);
    final lastPage =
        totalBalita == 0 ? 1 : ((totalBalita + perPage - 1) ~/ perPage);

    final items = List.generate(count, (idx) {
      final num = start + idx + 1;
      return BalitaMonitoringItem(
        id: '$num',
        nama: 'Balita Uji $num',
        nik: '351201120521${num.toString().padLeft(4, '0')}',
        usia: '24 Bulan',
        tanggalLahir: '04 Des 2024',
        ibu: 'Ny. Siti $num',
        tanggalUkur: '04 Des 2026',
        pbTb: 85.0,
        bb: 11.2,
        lila: 14.0,
        statusKey: 'normal',
        highlightLabel: 'Sesuai KMS',
        statusPertumbuhan: 'normal',
        zScore: '0.10',
        initial: 'B$num',
        avatarColor: Colors.green,
        jenisKelamin: 'L',
      );
    });

    return MonitoringPage(
      success: true,
      message: 'OK',
      summary: MonitoringSummary(
        total: totalBalita,
        normal: totalBalita,
        pendek: 0,
        sangatPendek: 0,
      ),
      balita: items,
      meta: MonitoringMeta(
        currentPage: page,
        lastPage: lastPage,
        perPage: perPage,
        total: totalBalita,
        from: count > 0 ? start + 1 : 0,
        to: count > 0 ? start + count : 0,
      ),
    );
  }
}

class _FakeProfilBalitaService extends ProfilBalitaService {
  final List<RiwayatPengukuran> allPengukuran;
  final List<RiwayatLayanan> allLayanan;
  final List<int> requestedPengukuranPages = [];
  final List<int> requestedLayananPages = [];

  _FakeProfilBalitaService({
    required this.allPengukuran,
    required this.allLayanan,
  });

  @override
  Future<ProfilBalita> getProfil(
    int balitaId, {
    int pengukuranPage = 1,
    int pengukuranPerPage = 5,
    int riwayatLayananPage = 1,
    int riwayatLayananPerPage = 5,
  }) async {
    requestedPengukuranPages.add(pengukuranPage);
    requestedLayananPages.add(riwayatLayananPage);

    final pengStart = (pengukuranPage - 1) * pengukuranPerPage;
    final pengSlice =
        allPengukuran.skip(pengStart).take(pengukuranPerPage).toList();
    final pengLastPage = allPengukuran.isEmpty
        ? 1
        : ((allPengukuran.length + pengukuranPerPage - 1) ~/ pengukuranPerPage);

    final layStart = (riwayatLayananPage - 1) * riwayatLayananPerPage;
    final laySlice =
        allLayanan.skip(layStart).take(riwayatLayananPerPage).toList();
    final layLastPage = allLayanan.isEmpty
        ? 1
        : ((allLayanan.length + riwayatLayananPerPage - 1) ~/
            riwayatLayananPerPage);

    return ProfilBalita(
      id: balitaId,
      kode: 'BLT-007',
      nama: 'Arkan Pratama',
      nik: '3512011205230066',
      jenisKelamin: 'L',
      tanggalLahir: '04 Des 2024',
      usiaBulan: 24,
      orangTua: 'Ibu Lina',
      hubunganOrangTua: 'Ibu',
      domisili: 'Desa Sukamaju',
      posyandu: 'Posyandu Jambu 77',
      latestPengukuran: allPengukuran.isNotEmpty ? allPengukuran.first : null,
      pengukuran: pengSlice,
      pengukuranTotal: allPengukuran.length,
      pengukuranMeta: KmsPaginationMeta(
        currentPage: pengukuranPage,
        lastPage: pengLastPage,
        perPage: pengukuranPerPage,
        total: allPengukuran.length,
        from: pengSlice.isEmpty ? 0 : pengStart + 1,
        to: pengSlice.isEmpty ? 0 : pengStart + pengSlice.length,
      ),
      riwayatLayanan: laySlice,
      riwayatLayananTotal: allLayanan.length,
      riwayatLayananMeta: KmsPaginationMeta(
        currentPage: riwayatLayananPage,
        lastPage: layLastPage,
        perPage: riwayatLayananPerPage,
        total: allLayanan.length,
        from: laySlice.isEmpty ? 0 : layStart + 1,
        to: laySlice.isEmpty ? 0 : layStart + laySlice.length,
      ),
    );
  }
}

void main() {
  group('PrevantaPaginationBar Smart Ellipsis & Responsive 360dp', () {
    test('buildPageTokens menghasilkan urutan halaman pintar yang tepat', () {
      expect(PrevantaPaginationBar.buildPageTokens(1, 1), [1]);
      expect(PrevantaPaginationBar.buildPageTokens(2, 5), [1, 2, 3, 4, 5]);
      expect(
        PrevantaPaginationBar.buildPageTokens(1, 12),
        [1, 2, 3, 4, null, 12],
      );
      expect(
        PrevantaPaginationBar.buildPageTokens(6, 12),
        [1, null, 5, 6, 7, null, 12],
      );
      expect(
        PrevantaPaginationBar.buildPageTokens(11, 12),
        [1, null, 9, 10, 11, 12],
      );
    });

    testWidgets('PrevantaPaginationBar bebas overflow pada layar 360dp & memicu callback',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int? selectedPage;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: PrevantaPaginationBar(
                  currentPage: 6,
                  lastPage: 50,
                  totalItems: 500,
                  fromItem: 51,
                  toItem: 60,
                  itemLabel: 'balita',
                  onPageSelected: (p) => selectedPage = p,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Menampilkan 51–60 dari 500 balita • Hal 6/50'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('pagination_next')));
      expect(selectedPage, 7);

      await tester.tap(find.byKey(const ValueKey('pagination_prev')));
      expect(selectedPage, 5);
    });
  });

  group('Role Orang Tua — Optimasi Riwayat Anak', () {
    testWidgets('PemeriksaanLamaCard tidak membangun detail sebelum diketuk (conditional build)',
        (tester) async {
      const sample = PemeriksaanModel(
        usiaBulan: 59,
        judul: 'Pemeriksaan Usia 59 Bulan',
        tanggalLokasi: '04 November 2026 • Posyandu Terpadu',
        verifikator: 'Bidan Mawar',
        tb: MetrikModel(
          nilai: 109.5,
          unit: 'cm',
          footerLabel: 'Z-Score TB/U',
          footerNilai: '0.02 SD',
          badge: 'Normal',
          level: 'ok',
          ringkas: '0.02 SD',
        ),
        bb: MetrikModel(
          nilai: 18.4,
          digits: 2,
          unit: 'kg',
          footerLabel: 'Status BB',
          footerNilai: 'Normal',
          badge: 'Normal',
          level: 'ok',
          ringkas: 'Normal',
        ),
        lila: MetrikModel(
          nilai: 17.0,
          unit: 'cm',
          footerLabel: 'Status LiLA',
          footerNilai: 'Hijau',
          badge: 'Normal',
          level: 'ok',
          ringkas: 'Hijau',
        ),
        lk: MetrikModel(
          nilai: 50.8,
          unit: 'cm',
          footerLabel: 'Klasifikasi',
          footerNilai: 'Ideal',
          badge: 'Normosefali',
          level: 'ok',
          ringkas: 'Normal',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PemeriksaanLamaCard(data: sample),
          ),
        ),
      );

      // Saat collapsed, subtree detail tidak boleh ada di widget tree
      expect(find.text('Pemeriksaan Usia 59 Bulan'), findsOneWidget);
      expect(find.text('Verifikasi: Bidan Mawar'), findsNothing);

      // Setelah diketuk, detail muncul
      await tester.tap(find.text('Pemeriksaan Usia 59 Bulan'));
      await tester.pumpAndSettle();
      expect(find.text('Verifikasi: Bidan Mawar'), findsOneWidget);
    });

    testWidgets('RiwayatScreen mempaginasi 60 bulan per 10 item dan mengganti halaman',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fakeService = _FakeRiwayatService(
        totalPengukuran: 60,
        totalImunisasi: 13,
      );

      await tester.pumpWidget(
        MaterialApp(home: RiwayatScreen(service: fakeService)),
      );
      await tester.pumpAndSettle();

      expect(fakeService.requestedPages, [1]);
      expect(find.byType(PemeriksaanTerbaruCard), findsOneWidget);
      expect(find.text('Pemeriksaan Usia 60 Bulan'), findsOneWidget);
      // Usia 45 berada di halaman 2 — tidak boleh ikut di-build pada halaman 1
      expect(find.text('Pemeriksaan Usia 45 Bulan'), findsNothing);

      // Gulir sampai footer terlihat agar pagination bar berada di atas BottomNav
      await tester.scrollUntilVisible(
        find.byType(EnkripsiFooter),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();

      expect(fakeService.requestedPages, [1, 2]);
      expect(find.byType(PemeriksaanTerbaruCard), findsNothing);
      expect(find.text('Pemeriksaan Usia 50 Bulan'), findsOneWidget);
      expect(find.text('Pemeriksaan Usia 60 Bulan'), findsNothing);

      // Pindah ke tab Imunisasi & Vitamin (13 item -> 2 halaman)
      await tester.tap(find.text('Imunisasi & Vitamin'));
      await tester.pumpAndSettle();
      expect(find.text('13 Riwayat Tercatat'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(SyncInfoBox),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Menampilkan 1–10 dari 13 riwayat layanan • Hal 1/2'),
        findsOneWidget,
      );
    });
  });

  group('Role Kader & Bidan — Paginasi Monitoring Balita (Maks 10 Card)', () {
    testWidgets('Monitoring Balita memuat maksimal 10 card per halaman & mengganti halaman',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fakeService = _FakeMonitoringService(totalBalita: 25);

      await tester.pumpWidget(
        MaterialApp(
          home: SharedMonitoringBalitaScreen(
            role: 'kader',
            service: fakeService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakeService.requestedPerPages, [10]);
      expect(find.text('Balita Uji 1'), findsOneWidget);
      expect(find.text('Balita Uji 11'), findsNothing);

      // Gulir ke pagination bar di bawah
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('pagination_page_2')),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        find.text('Menampilkan 1–10 dari 25 balita • Hal 1/3'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();

      expect(fakeService.requestedPages, [1, 2]);
      expect(find.text('Balita Uji 11'), findsOneWidget);
      expect(find.text('Balita Uji 1'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Role Kader & Bidan — Profil & KMS Balita (Paginasi 5 per Halaman)', () {
    testWidgets('Mempaginasi Timbangan & Imunisasi/Vit per 5 item dengan kontrol halaman < 1 2 3 ... >',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final pengukuranList = List.generate(
        24,
        (i) => RiwayatPengukuran(
          usiaBulan: 24 - i,
          tanggal: '${(i + 1).toString().padLeft(2, '0')} Des 2026',
          terverifikasi: true,
          tinggi: 78.5 - (i * 0.5),
          berat: 9.4 - (i * 0.1),
          lila: 13.3,
          lingkarKepala: 45.6,
          zScore: -2.45,
          status: 'pendek',
        ),
      );

      final layananList = List.generate(
        8,
        (i) => RiwayatLayanan(
          id: i + 1,
          jenis: i.isEven ? 'imunisasi' : 'vitamin',
          nama: 'Layanan Ke-${i + 1}',
          tanggal: '04 Des 2026',
          status: 'Sudah diberikan',
          petugas: 'Kader Sari',
        ),
      );

      final fakeService = _FakeProfilBalitaService(
        allPengukuran: pengukuranList,
        allLayanan: layananList,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KaderProfilBalitaPage(
            initialBalitaId: 7,
            service: fakeService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();

      expect(find.text('Timbangan (24)'), findsOneWidget);
      expect(
        find.text('Menampilkan 1–5 dari 24 pengukuran • Hal 1/5'),
        findsOneWidget,
      );
      // Halaman 1: usia 24..20 (1 Thn 8 Bln tampil, 1 Thn 7 Bln belum tampil)
      expect(find.textContaining('1 Thn 8 Bln'), findsOneWidget);
      expect(find.textContaining('1 Thn 7 Bln'), findsNothing);

      // Pindah ke halaman 2 -> memuat usia 19..15 (1 Thn 7 Bln tampil)
      await tester.tap(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();

      expect(fakeService.requestedPengukuranPages, [1, 2]);
      expect(
        find.text('Menampilkan 6–10 dari 24 pengukuran • Hal 2/5'),
        findsOneWidget,
      );
      expect(find.textContaining('1 Thn 7 Bln'), findsOneWidget);
      expect(find.textContaining('1 Thn 8 Bln'), findsNothing);

      // Pindah ke sub-tab Imunisasi & Vit (8 item -> 2 halaman)
      await tester.ensureVisible(find.text('Imunisasi & Vit (8)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Imunisasi & Vit (8)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Menampilkan 1–5 dari 8 riwayat layanan • Hal 1/2'),
        findsOneWidget,
      );
      expect(find.text('Layanan Ke-5'), findsOneWidget);
      expect(find.text('Layanan Ke-6'), findsNothing);

      await tester.ensureVisible(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pagination_page_2')));
      await tester.pumpAndSettle();

      expect(fakeService.requestedLayananPages.last, 2);
      expect(
        find.text('Menampilkan 6–8 dari 8 riwayat layanan • Hal 2/2'),
        findsOneWidget,
      );
      expect(find.text('Layanan Ke-6'), findsOneWidget);
      expect(find.text('Layanan Ke-5'), findsNothing);
    });
  });
}
