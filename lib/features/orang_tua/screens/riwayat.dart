import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/shared/widgets/prevanta_pagination_bar.dart';

import '../models/riwayat_model.dart';
import '../service/riwayat_service.dart';
import '../widgets/anakku_widgets.dart';
import '../widgets/bottom_nav_orangTua.dart';
import '../widgets/riwayat_widgets.dart';

class RiwayatScreen extends StatefulWidget {
  final RiwayatService? service;

  const RiwayatScreen({super.key, this.service});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  static const int _perPage = 10;
  static const List<Color> _warnaBadgeLama = [
    Color(0xFF334155),
    Color(0xFF64748B),
  ];

  late final RiwayatService _service;
  final ScrollController _scrollController = ScrollController();

  RiwayatDashboardModel? _data;
  bool _isLoading = true;
  bool _isPageChanging = false;
  int _tabIndex = 0; // 0 = Antropometri, 1 = Imunisasi & Vitamin
  int _pengukuranPage = 1;
  int _imunisasiPage = 1;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? RiwayatService();
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load({
    int? anakId,
    int? pengukuranPage,
    int? imunisasiPage,
    bool isPageChange = false,
  }) async {
    final targetPengukuranPage = pengukuranPage ?? _pengukuranPage;
    final targetImunisasiPage = imunisasiPage ?? _imunisasiPage;

    setState(() {
      if (isPageChange && _data != null) {
        _isPageChanging = true;
      } else {
        _isLoading = true;
      }
    });

    final data = await _service.getRiwayat(
      anakId: anakId ?? _data?.anakAktif?.id,
      page: targetPengukuranPage,
      perPage: _perPage,
      imunisasiPage: targetImunisasiPage,
      imunisasiPerPage: _perPage,
    );

    if (!mounted) return;
    setState(() {
      if (data != null) {
        _data = data;
        _pengukuranPage = data.pengukuranMeta.currentPage;
        _imunisasiPage = data.imunisasiMeta.currentPage;
      }
      _isLoading = false;
      _isPageChanging = false;
    });

    if (isPageChange && data != null && _scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onGantiAnak(int id) {
    _pengukuranPage = 1;
    _imunisasiPage = 1;
    _load(anakId: id, pengukuranPage: 1, imunisasiPage: 1);
  }

  void _onRefresh() {
    _load(
      anakId: _data?.anakAktif?.id,
      pengukuranPage: 1,
      imunisasiPage: 1,
    );
  }

  void _onPengukuranPageSelected(int page) {
    if (_isPageChanging) return;
    _load(
      anakId: _data?.anakAktif?.id,
      pengukuranPage: page,
      imunisasiPage: _imunisasiPage,
      isPageChange: true,
    );
  }

  void _onImunisasiPageSelected(int page) {
    if (_isPageChanging) return;
    _load(
      anakId: _data?.anakAktif?.id,
      pengukuranPage: _pengukuranPage,
      imunisasiPage: page,
      isPageChange: true,
    );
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
    final bool hasChild = anakAktif != null && data.daftarAnak.isNotEmpty;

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
            onRefresh: () async => _onRefresh(),
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // ── HEADER & SELECTOR ANAK ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                        if (!hasChild)
                          EmptyAnakCard(
                            onRefresh: _load,
                            subtitle:
                                'Belum ada data anak yang terdaftar pada akun Anda. Silakan hubungi kader Posyandu setempat untuk mendaftarkan buah hati Anda agar riwayat pemeriksaan dapat ditampilkan.',
                          )
                        else ...[
                          AnakSelectorCard(
                            anak: anakAktif,
                            daftarAnak: data.daftarAnak,
                            onGanti: _onGantiAnak,
                          ),
                          const SizedBox(height: 18),
                          RiwayatTabSwitcher(
                            index: _tabIndex,
                            onChanged: (i) => setState(() => _tabIndex = i),
                          ),
                          const SizedBox(height: 16),
                          if (_tabIndex == 1) ...[
                            ImunisasiHeader(
                              jumlah: data.imunisasiMeta.total,
                              onBukuKia: () {},
                            ),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),

                // ── LIST KONTEN LAZY (SLIVERLIST.BUILDER) ──
                if (hasChild) ..._buildTabSlivers(data),

                // ── PAGINATION BAR & FOOTER ──
                if (hasChild)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 112),
                      child: Column(
                        children: [
                          if (_tabIndex == 0 &&
                              data.pengukuranMeta.hasMultiplePages) ...[
                            PrevantaPaginationBar(
                              currentPage: data.pengukuranMeta.currentPage,
                              lastPage: data.pengukuranMeta.lastPage,
                              totalItems: data.pengukuranMeta.total,
                              fromItem: data.pengukuranMeta.from,
                              toItem: data.pengukuranMeta.to,
                              itemLabel: 'pemeriksaan',
                              isLoading: _isPageChanging,
                              onPageSelected: _onPengukuranPageSelected,
                            ),
                            const SizedBox(height: 16),
                          ] else if (_tabIndex == 1 &&
                              data.imunisasiMeta.hasMultiplePages) ...[
                            PrevantaPaginationBar(
                              currentPage: data.imunisasiMeta.currentPage,
                              lastPage: data.imunisasiMeta.lastPage,
                              totalItems: data.imunisasiMeta.total,
                              fromItem: data.imunisasiMeta.from,
                              toItem: data.imunisasiMeta.to,
                              itemLabel: 'riwayat layanan',
                              isLoading: _isPageChanging,
                              onPageSelected: _onImunisasiPageSelected,
                            ),
                            const SizedBox(height: 16),
                          ] else
                            const SizedBox(height: 8),
                          if (_tabIndex == 0)
                            const EnkripsiFooter()
                          else
                            SyncInfoBox(diperbarui: data.diperbaruiLabel),
                        ],
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 108)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTabSlivers(RiwayatDashboardModel data) {
    if (_isPageChanging) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 42),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryDark),
            ),
          ),
        ),
      ];
    }

    if (_tabIndex == 0) {
      final pengukuran = data.pengukuran.take(_perPage).toList();
      if (pengukuran.isEmpty) {
        return const [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: RiwayatKosong(pesan: 'Belum ada riwayat pengukuran.'),
            ),
          ),
        ];
      }

      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: pengukuran.length,
            itemBuilder: (context, index) {
              final item = pengukuran[index];
              final isLatestCard =
                  item.terbaru && data.pengukuranMeta.currentPage == 1 && index == 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: isLatestCard
                    ? PemeriksaanTerbaruCard(
                        key: ValueKey('terbaru_${item.usiaBulan}_${item.tanggalLokasi}'),
                        data: item,
                      )
                    : PemeriksaanLamaCard(
                        key: ValueKey(
                          'lama_${data.pengukuranMeta.currentPage}_${index}_${item.usiaBulan}',
                        ),
                        data: item,
                        badgeColor: _warnaBadgeLama[index % _warnaBadgeLama.length],
                      ),
              );
            },
          ),
        ),
      ];
    }

    final imunisasi = data.imunisasi.take(_perPage).toList();
    if (imunisasi.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: RiwayatKosong(
              pesan: 'Belum ada riwayat imunisasi & vitamin.',
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.builder(
          itemCount: imunisasi.length,
          itemBuilder: (context, index) {
            final item = imunisasi[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ImunisasiCard(
                key: ValueKey(
                  'imun_${data.imunisasiMeta.currentPage}_${index}_${item.nama}',
                ),
                data: item,
              ),
            );
          },
        ),
      ),
    ];
  }
}
