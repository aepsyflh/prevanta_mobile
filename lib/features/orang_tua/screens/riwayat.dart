import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';

import '../models/riwayat_model.dart';
import '../service/riwayat_service.dart';
import '../widgets/anakku_widgets.dart';
import '../widgets/riwayat_widgets.dart';
import '../widgets/bottom_nav_orangTua.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final RiwayatService _service = RiwayatService();
  RiwayatDashboardModel? _data;
  bool _isLoading = true;
  int _tabIndex = 0; // 0 = Antropometri, 1 = Imunisasi & Vitamin

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? anakId}) async {
    setState(() => _isLoading = true);
    final data = await _service.getRiwayat(anakId: anakId);
    if (!mounted) return;
    setState(() {
      _data = data;
      _isLoading = false;
    });
  }
  void _onNavTap(int index) {
    if (index == 1) return; // sedang di Riwayat
    final routes = [
      AppRoutes.ortuAnakku,
      AppRoutes.ortuRiwayat,
      AppRoutes.ortuEdukasi,
      AppRoutes.ortuProfil,
    ];
    Navigator.pushReplacementNamed(context, routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            top: true,
            bottom: false,
            child: _buildBody(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 1,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _data == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDark),
      );
    }

    final data = _data;
    if (data == null) {
      return OrtuErrorStateView(
        title: 'Riwayat Belum Dapat Dimuat',
        message:
            'Tidak dapat mengambil data riwayat anak dari server. Periksa koneksi internet Anda lalu coba lagi.',
        onRetry: _load,
      );
    }

    final anakAktif = data.anakAktif;

    return Column(
      children: [
        PrevantaAppBar(
          namaPosyandu: data.posyanduNama,
          jumlahNotifikasi: data.notifCount,
          onNotifikasiTap: () {
            Navigator.pushNamed(context, AppRoutes.ortuNotifikasi);
          },
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primaryDark,
            onRefresh: () => _load(anakId: anakAktif?.id),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Anak',
                    style: AppTextStyles.pageTitle,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Pantau rekapitulasi pengukuran antropometri, status imunisasi, dan vitamin buah hati Anda.',
                    style: AppTextStyles.pageSubtitle.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  if (anakAktif == null || data.daftarAnak.isEmpty)
                    EmptyAnakCard(
                      onRefresh: _load,
                      subtitle:
                          'Belum ada data anak yang terdaftar pada akun Anda. Silakan hubungi kader Posyandu setempat untuk mendaftarkan buah hati Anda agar riwayat pemeriksaan dapat ditampilkan.',
                    )
                  else ...[
                    AnakSelectorCard(
                      anak: anakAktif,
                      daftarAnak: data.daftarAnak,
                      onGanti: (id) => _load(anakId: id),
                    ),
                    const SizedBox(height: 18),
                    RiwayatTabSwitcher(
                      index: _tabIndex,
                      onChanged: (i) => setState(() => _tabIndex = i),
                    ),
                    const SizedBox(height: 16),
                    if (_tabIndex == 0)
                      ..._tabAntropometri(data)
                    else
                      ..._tabImunisasi(data),
                    const SizedBox(height: 18),
                    if (_tabIndex == 0)
                      const EnkripsiFooter()
                    else
                      SyncInfoBox(diperbarui: data.diperbaruiLabel),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _tabAntropometri(RiwayatDashboardModel data) {
    if (data.pengukuran.isEmpty) {
      return const [RiwayatKosong(pesan: 'Belum ada riwayat pengukuran.')];
    }
    const warnaBadge = [Color(0xFF334155), Color(0xFF64748B)];
    var urutanLama = 0;

    return [
      for (final p in data.pengukuran) ...[
        if (p.terbaru)
          PemeriksaanTerbaruCard(data: p)
        else
          PemeriksaanLamaCard(
            data: p,
            badgeColor: warnaBadge[urutanLama++ % warnaBadge.length],
          ),
        const SizedBox(height: 14),
      ],
    ];
  }

  List<Widget> _tabImunisasi(RiwayatDashboardModel data) {
    return [
      ImunisasiHeader(
        jumlah: data.imunisasi.length,
        onBukuKia: () {},
      ),
      const SizedBox(height: 14),
      if (data.imunisasi.isEmpty)
        const RiwayatKosong(pesan: 'Belum ada riwayat imunisasi & vitamin.')
      else
        for (final i in data.imunisasi) ...[
          ImunisasiCard(data: i),
          const SizedBox(height: 12),
        ],
    ];
  }
}
