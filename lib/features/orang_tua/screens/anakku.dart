import 'dart:async';
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';

import '../../../app/routes/app_routes.dart'; // berisi AppRoutes
import '../../../core/service/push_notification_service.dart';
import '../../auth/service/auth_service.dart';
import '../../kader/service/edukasi_service.dart';
import '../models/anakku_model.dart';
import '../models/article_model.dart';
import '../service/anakku_service.dart'; // berisi AnakkuService
import '../widgets/anakku_widgets.dart';
import '../widgets/bottom_nav_orangTua.dart';
import '../widgets/notifikasi_settings_sheet.dart';

class AnakkuScreen extends StatefulWidget {
  const AnakkuScreen({super.key});

  @override
  State<AnakkuScreen> createState() => _AnakkuScreenState();
}

class _AnakkuScreenState extends State<AnakkuScreen> {
  final AnakkuService _service = AnakkuService();
  AnakkuDashboardModel? _dashboardData;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(showNotificationPermissionPrePrompt(context));
      unawaited(PushNotificationService.instance.syncSchedulesFromApi());
    });
  }

  // fetch data dari API Laravel
  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _service.getDashboardData();
    if (!mounted) return;

    if (result.isUnauthorized) {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
      return;
    }

    final data = result.data;
    if (data == null) {
      setState(() {
        _dashboardData = null;
        _errorMessage = result.errorMessage ?? 'Data belum bisa dimuat.';
        _isLoading = false;
      });
      return;
    }

    List<ArticleModel> edukasi = data.edukasiTerbaruList;
    if (edukasi.isEmpty) {
      final edukasiResult = await EdukasiService().getEdukasi();
      if (!mounted) return;
      if (edukasiResult.success && edukasiResult.articles.isNotEmpty) {
        edukasi = edukasiResult.articles;
      }
    }

    setState(() {
      _dashboardData = data.copyWith(edukasiTerbaruList: edukasi);
      _errorMessage = null;
      _isLoading = false;
    });
  }

  /// Filter materi edukasi yang memiliki rentang waktu dalam 2 minggu terakhir (14 hari).
  List<ArticleModel> _getEdukasiDuaMinggu(List<ArticleModel> articles) {
    if (articles.isEmpty) return [];

    final now = DateTime.now();
    final twoWeeksAgo = now.subtract(const Duration(days: 14));

    // Filter yang diupload/dibuat dalam 14 hari terakhir
    final filtered = articles.where((art) {
      if (art.createdAt == null) {
        return true; // Jika dari dummy atau sudah difilter oleh backend
      }
      return !art.createdAt!.isBefore(twoWeeksAgo);
    }).toList();

    // Fallback jika belum ada dalam 14 hari terakhir agar tampilan card tidak kosong
    if (filtered.isEmpty) {
      return articles.take(5).toList();
    }

    return filtered;
  }

    // navigasi bottom bar: 0=Dashboard, 1=Riwayat, 2=Edukasi, 3=Profil
  void _handleBottomNavTap(int index) {
    if (index == 0) return; // sudah di Dashboard (Anakku)
    if (index == 1) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuRiwayat);
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuEdukasi);
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuProfil);
    }
  }

  void _bukaKms(int balitaId) {
    Navigator.pushNamed(context, AppRoutes.ortuMonitoring, arguments: balitaId);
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
        currentIndex: 0,
        onTap: _handleBottomNavTap,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDark),
      );
    }

    final data = _dashboardData;
    if (data == null) {
      return OrtuErrorStateView(
        title: 'Dashboard Belum Dapat Dimuat',
        message: _errorMessage ??
            'Terjadi kendala saat mengambil data. Silakan periksa koneksi Anda lalu coba lagi.',
        onRetry: _loadDashboard,
      );
    }

    final lebarLayar = MediaQuery.of(context).size.width;
    final horizontalPadding = lebarLayar < 380 ? 12.0 : 16.0;

    return Column(
      children: [
        PrevantaAppBar(
          namaPosyandu: data.posyanduNama,
          jumlahNotifikasi: data.notifCount,
          horizontalPadding: horizontalPadding,
          onNotifikasiTap: () {
            Navigator.pushNamed(context, AppRoutes.ortuNotifikasi);
          },
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primaryDark,
            onRefresh: _loadDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 108),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: WelcomeBanner(
                      tanggal: data.tanggalHariIni,
                      sapaan: data.sapaanKeluarga,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ---- Agenda terdekat ----
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: SectionHeader(
                      judul: 'Agenda Terdekat',
                      badge: data.periodeSiklus,
                      denganGarisAksen: true,
                    ),
                  ),

                  const SizedBox(height: 12),
                  if (data.agendaList.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: const Text(
                        'Belum ada agenda posyandu.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AnakkuColors.textMuted,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 210,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: data.agendaList.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => AgendaCard(
                          agenda: data.agendaList[i],
                          width: (lebarLayar * 0.65).clamp(240.0, 275.0),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // ---- Daftar anak ----
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: SectionHeader(
                      judul: 'Daftar Anak Saya',
                      badge: '${data.anakList.length} Anak Aktif',
                      subjudul:
                          'Pilih balita untuk cek buku KMS WHO interaktif, grafik kurva Z-score, dan riwayat intervensi.',
                      badgeBackground: AnakkuColors.primarySoft,
                      badgeColor: AnakkuColors.primary,
                    ),
                  ),

                  const SizedBox(height: 14),
                  if (data.anakList.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: EmptyAnakCard(onRefresh: _loadDashboard),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Column(
                        children: data.anakList.map((anak) {
                          return AnakCard(
                            anak: anak,
                            onLihatKms: () => _bukaKms(anak.id),
                          );
                        }).toList(),
                      ),
                    ),

                  const SizedBox(height: 28),

                  // ---- Edukasi Terbaru / Terpopuler (Rentang 2 Minggu) ----
                  EdukasiTerbaruSection(
                    articles: _getEdukasiDuaMinggu(data.edukasiTerbaruList),
                    onSelengkapnyaTap: () {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.ortuEdukasi,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
