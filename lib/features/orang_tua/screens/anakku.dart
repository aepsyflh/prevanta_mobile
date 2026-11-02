import 'package:flutter/material.dart';

import '../../../app/routes/app_routes.dart'; // berisi AppRoutes
import '../service/anakku_service.dart'; // berisi AnakkuService

import '../models/anakku_model.dart';
import '../widgets/anakku_widgets.dart';

class AnakkuScreen extends StatefulWidget {
  const AnakkuScreen({super.key});

  @override
  State<AnakkuScreen> createState() => _AnakkuScreenState();
}

class _AnakkuScreenState extends State<AnakkuScreen> {
  final AnakkuService _service = AnakkuService();
  AnakkuDashboardModel? _dashboardData;
  bool _isLoading = true;
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    final data = await _service.getDashboardData();
    if (!mounted) return;
    setState(() {
      _dashboardData = data;
      _isLoading = false;
    });
  }

  void _handleBottomNavTap(int index) {
    if (index == _currentNavIndex) return;

    if (index == 0) {
      setState(() => _currentNavIndex = 0);
    } else if (index == 1) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuMonitoring);
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuRiwayat);
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.ortuEdukasi);
    }
  }

  void _bukaKms() {
    Navigator.pushReplacementNamed(context, AppRoutes.ortuMonitoring);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnakkuColors.background,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: _handleBottomNavTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AnakkuColors.primary,
        unselectedItemColor: AnakkuColors.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.monitor_heart_outlined), label: 'Monitoring'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded), label: 'Riwayat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined), label: 'Edukasi'),
        ],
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
              onNotifikasiTap: () {},
              onProfilTap: () {},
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
                  style: TextStyle(
                    fontSize: 12,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              )
            else
              SizedBox(
                height: 205,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: data.agendaList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => AgendaCard(
                    agenda: data.agendaList[i],
                    width: lebarLayar * 0.86,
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
                  style: TextStyle(
                    fontSize: 12,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: data.anakList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, i) => AnakCard(
                  anak: data.anakList[i],
                  onTap: _bukaKms,
                  onLihatKms: _bukaKms,
                ),
              ),
          ],
        ),
      ),
    );
  }
}