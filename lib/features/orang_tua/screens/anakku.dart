import 'package:flutter/material.dart';

import '../../../app/routes/app_routes.dart'; // berisi AppRoutes
import '../service/anakku_service.dart'; // berisi AnakkuService

import '../models/anakku_model.dart';
import '../widgets/anakku_widgets.dart';
import '../widgets/bottom_nav_orangTua.dart';

class AnakkuScreen extends StatefulWidget {
  const AnakkuScreen({super.key});

  @override
  State<AnakkuScreen> createState() => _AnakkuScreenState();
}

class _AnakkuScreenState extends State<AnakkuScreen> {
  final AnakkuService _service = AnakkuService();
  AnakkuDashboardModel? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  // fetch data dari API Laravel
  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    final data = await _service.getDashboardData();
    if (!mounted) return;
    setState(() {
      _dashboardData = data;
      _isLoading = false;
    });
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
      backgroundColor: AnakkuColors.background,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNav(
        currentIndex: 0,
        onTap: _handleBottomNavTap,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AnakkuColors.primary),
      );
    }

    final data = _dashboardData;
    if (data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Data belum bisa dimuat.',
              style: TextStyle(color: AnakkuColors.textMuted),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadDashboard,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final lebarLayar = MediaQuery.of(context).size.width;

    return RefreshIndicator(
      color: AnakkuColors.primary,
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrevantaAppBar(
              namaPosyandu: data.posyanduNama,
              jumlahNotifikasi: data.notifCount,
              onNotifikasiTap: () {
                Navigator.pushNamed(context, AppRoutes.ortuNotifikasi);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: WelcomeBanner(
                tanggal: data.tanggalHariIni,
                sapaan: data.sapaanKeluarga,
              ),
            ),
            const SizedBox(height: 28),

            // ---- Agenda terdekat ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(
                judul: 'Agenda Terdekat',
                badge: data.periodeSiklus,
                denganGarisAksen: true,
              ),
            ),

            const SizedBox(height: 12),
            if (data.agendaList.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Belum ada agenda posyandu.',
                  style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
                ),
              )
            else
              SizedBox(
                height: 210,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Belum ada data anak.',
                  style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: data.anakList.map((anak) {
                    return AnakCard(
                      anak: anak,
                      onLihatKms: () => _bukaKms(anak.id),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
