import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/orang_tua/models/anakku_model.dart';
import 'package:prevanta_mobile/features/orang_tua/service/anakku_service.dart';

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

  @override
  Widget build(BuildContext context) {
    final data = _dashboardData ?? _service.getDummyFigmaData();

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. HEADER TOP BAR + PILL POSYANDU
                      _buildTopHeader(data),
                      const SizedBox(height: 16),

                      // 2. HERO WELCOME BANNER
                      _buildHeroWelcomeCard(data),
                      const SizedBox(height: 22),

                      // 3. SECTION AGENDA TERDEKAT (HORIZONTAL CAROUSEL)
                      _buildAgendaSectionHeader(data.periodeSiklus),
                      const SizedBox(height: 12),
                      _buildAgendaCarousel(data.agendaList),
                      const SizedBox(height: 24),

                      // 4. SECTION DAFTAR ANAK SAYA
                      _buildDaftarAnakHeader(data.anakList.length),
                      const SizedBox(height: 14),
                      if (data.anakList.isEmpty)
                        _buildEmptyAnakState()
                      else
                        ...data.anakList.map(_buildAnakCard),
                    ],
                  ),
                ),
              ),
      ),
      bottomNavigationBar: AppBottomNavBar.orangTua(
        currentIndex: _currentNavIndex,
        onTap: _handleBottomNavTap,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 1. HEADER TOP BAR
  // ─────────────────────────────────────────────────────────────
  Widget _buildTopHeader(AnakkuDashboardModel data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Prevanta
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo_prevanta.png',
                  height: 38,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Column(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE05A74),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_border_rounded,
                          color: Color(0xFFE05A74),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Prevanta',
                        style: AppTextStyles.captionSemiBold.copyWith(
                          color: const Color(0xFFB02A5A),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Notifikasi & Profil
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF473C38),
                        size: 26,
                      ),
                    ),
                    if (data.notifCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5.5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB84A62),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text(
                            '${data.notifCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7B3346),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Pill Badge Nama Posyandu
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF962E40),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            data.posyanduNama,
            style: AppTextStyles.captionSemiBold.copyWith(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 2. HERO WELCOME CARD
  // ─────────────────────────────────────────────────────────────
  Widget _buildHeroWelcomeCard(AnakkuDashboardModel data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFC2828D),
            Color(0xFFDFB3BC),
            Color(0xFFFDFBFB),
          ],
          stops: [0.0, 0.52, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B3346).withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang,',
            style: AppTextStyles.h2.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF231F20),
              height: 1.2,
            ),
          ),
          Text(
            data.sapaanKeluarga,
            style: AppTextStyles.h2.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF962E40),
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              'Pantau nutrisi, grafik KMS WHO balita tercinta, serta jadwal posyandu dan imunisasi terjadwal langsung dari genggaman anda',
              style: AppTextStyles.captionRegular.copyWith(
                fontSize: 11,
                color: const Color(0xFF2D2527),
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 14,
                color: Color(0xFF3B3033),
              ),
              const SizedBox(width: 6),
              Text(
                data.tanggalHariIni,
                style: AppTextStyles.captionMedium.copyWith(
                  fontSize: 10.5,
                  color: const Color(0xFF3B3033),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 3. SECTION AGENDA TERDEKAT
  // ─────────────────────────────────────────────────────────────
  Widget _buildAgendaSectionHeader(String periodeSiklus) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFD64B65),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Agenda Terdekat',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E242B),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFEDF0F5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            periodeSiklus,
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 10.5,
              color: const Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgendaCarousel(List<AgendaPosyanduModel> agendaList) {
    if (agendaList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Text(
          'Belum ada jadwal posyandu terdekat.',
          style: AppTextStyles.captionRegular,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: agendaList.map((agenda) {
          return Container(
            width: 275,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF3E5E8), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 3.5,
                  width: double.infinity,
                  color: const Color(0xFFE0526C),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDECEF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              agenda.prioritasLabel,
                              style: AppTextStyles.badge.copyWith(
                                fontSize: 9.5,
                                color: const Color(0xFFD64B65),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              agenda.hariLagiLabel,
                              style: AppTextStyles.captionMedium.copyWith(
                                fontSize: 10,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        agenda.judul,
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        agenda.deskripsi,
                        style: AppTextStyles.captionRegular.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 44,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD94E67),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  agenda.bulanSingkat,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  agenda.tanggalHari,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  agenda.waktuLabel,
                                  style: AppTextStyles.captionSemiBold.copyWith(
                                    fontSize: 11,
                                    color: const Color(0xFF1E293B),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  agenda.lokasi,
                                  style: AppTextStyles.captionRegular.copyWith(
                                    fontSize: 10.5,
                                    color: const Color(0xFF64748B),
                                    height: 1.25,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 4. SECTION DAFTAR ANAK SAYA (SINKRON DENGAN WEBSITE & FIGMA)
  // ─────────────────────────────────────────────────────────────
  Widget _buildDaftarAnakHeader(int totalAnak) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daftar Anak Saya',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E242B),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '$totalAnak Anak Aktif',
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 10.5,
                  color: const Color(0xFFD64B65),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Pilih balita untuk cek buku KMS WHO interaktif, grafik kurva Z-score, dan riwayat intervensi.',
          style: AppTextStyles.captionRegular.copyWith(
            fontSize: 11.5,
            color: const Color(0xFF64748B),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyAnakState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.child_care_rounded,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 8),
          Text(
            'Belum Ada Anak Terdaftar',
            style: AppTextStyles.h3.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Data balita Anda akan muncul di sini setelah didaftarkan dan diverifikasi oleh kader/bidan posyandu.',
            textAlign: TextAlign.center,
            style: AppTextStyles.captionRegular,
          ),
        ],
      ),
    );
  }

  Widget _buildAnakCard(BalitaAnakkuModel anak) {
    // 3 Level Warna sesuai Website (anakku.blade.php): 'danger' | 'warning' | 'ok'
    final bool isDanger = anak.level == 'danger';
    final bool isWarning = anak.level == 'warning';

    final Color leftAccentColor = isDanger
        ? const Color(0xFFD94E67)
        : isWarning
            ? const Color(0xFFF59E0B)
            : const Color(0xFF16A34A);

    final Color measureBoxBg = isDanger
        ? const Color(0xFFFFF8F9)
        : isWarning
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFF3FBF6);

    final Color measureBoxBorder = isDanger
        ? const Color(0xFFFCE2E6)
        : isWarning
            ? const Color(0xFFFDE68A)
            : const Color(0xFFDCFCE7);

    final Color headerBadgeBg = isDanger
        ? const Color(0xFFFDE8EC)
        : isWarning
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFDCFCE7);

    final Color headerBadgeText = isDanger
        ? const Color(0xFFD64B65)
        : isWarning
            ? const Color(0xFFB45309)
            : const Color(0xFF15803D);

    final IconData statusIcon = isDanger
        ? Icons.warning_amber_rounded
        : isWarning
            ? Icons.error_outline_rounded
            : Icons.check_circle_outline_rounded;

    final bool isLaki = anak.jenisKelamin.toUpperCase() == 'L';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3E8EA), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Garis Vertikal Status di Sisi Kiri Kartu (Merah / Oranye / Hijau)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: Container(color: leftAccentColor),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A. IDENTITAS ANAK (Avatar Squircle + Nama/NIK/Usia + Chevron)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isLaki
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFFCE7F3),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.child_care_rounded,
                              color: isLaki
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFFDB2777),
                              size: 24,
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: isLaki
                                    ? const Color(0xFFD94E67)
                                    : const Color(0xFFEC4899),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  isLaki ? 'L' : 'P',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            anak.nama,
                            style: AppTextStyles.h3.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NIK: ${anak.nik}',
                            style: AppTextStyles.captionRegular.copyWith(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  anak.usiaLabel,
                                  style: AppTextStyles.captionSemiBold.copyWith(
                                    fontSize: 10.5,
                                    color: const Color(0xFF334155),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '•  Lahir: ${anak.tanggalLahir}',
                                style: AppTextStyles.captionRegular.copyWith(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF94A3B8),
                      size: 22,
                    ),
                  ],
                ),

                // B. BARIS INFO ORANG TUA & ALAMAT (Sama dengan Website)
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFEEF2F6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              anak.namaOrangTua,
                              style: AppTextStyles.captionMedium.copyWith(
                                fontSize: 11,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (anak.alamat != null && anak.alamat!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                anak.alamat!,
                                style: AppTextStyles.captionRegular.copyWith(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // C. KOTAK PENGUKURAN TERAKHIR (PB/TB, BB, LILA + Z-Score)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: measureBoxBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: measureBoxBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: headerBadgeText,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                anak.tanggalUkur,
                                style: AppTextStyles.captionMedium.copyWith(
                                  fontSize: 11,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: headerBadgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              anak.statusPertumbuhan,
                              style: AppTextStyles.badge.copyWith(
                                fontSize: 10.5,
                                color: headerBadgeText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 3 Kotak Metrik Antropometri
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricWhiteBox(
                              label: 'PB / TB',
                              value: anak.pbTb.toStringAsFixed(2),
                              unit: 'cm',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricWhiteBox(
                              label: 'BB',
                              value: anak.bb.toStringAsFixed(2),
                              unit: 'kg',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricWhiteBox(
                              label: 'LILA',
                              value: anak.lila.toStringAsFixed(2),
                              unit: 'cm',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Footnote Z-Score persis seperti Website
                      Text(
                        anak.zScoreFootnote,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.captionSemiBold.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),

                // D. PITA STATUS PERTUMBUHAN & Z-SCORE TERAKHIR
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: headerBadgeBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: measureBoxBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        statusIcon,
                        size: 15,
                        color: headerBadgeText,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: anak.statusPertumbuhan,
                                style: AppTextStyles.captionSemiBold.copyWith(
                                  fontSize: 11,
                                  color: headerBadgeText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (anak.zScoreTerakhirNote != null)
                                TextSpan(
                                  text: '  •  ${anak.zScoreTerakhirNote!}',
                                  style: AppTextStyles.captionRegular.copyWith(
                                    fontSize: 10.5,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // E. PITA TINDAK LANJUT & CATATAN BIDAN (Jika Ada)
                if (anak.tindakLanjutLabel != null ||
                    (anak.catatanPenyuluhan != null &&
                        anak.catatanPenyuluhan!.isNotEmpty)) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.medical_services_outlined,
                            size: 14,
                            color: Color(0xFFB45309),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                if (anak.tindakLanjutLabel != null)
                                  TextSpan(
                                    text: anak.tindakLanjutLabel!,
                                    style:
                                        AppTextStyles.captionSemiBold.copyWith(
                                      fontSize: 10.5,
                                      color: const Color(0xFFB45309),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                if (anak.catatanPenyuluhan != null &&
                                    anak.catatanPenyuluhan!.isNotEmpty)
                                  TextSpan(
                                    text: anak.tindakLanjutLabel != null
                                        ? ' • ${anak.catatanPenyuluhan!}'
                                        : anak.catatanPenyuluhan!,
                                    style:
                                        AppTextStyles.captionRegular.copyWith(
                                      fontSize: 10.5,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // F. TOMBOL LIHAT KMS
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: (isDanger || isWarning)
                      ? ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.ortuMonitoring,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD44D66),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.show_chart_rounded, size: 17),
                          label: Text(
                            'Lihat Buku KMS & Grafik WHO',
                            style: AppTextStyles.button.copyWith(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.ortuMonitoring,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD44D66),
                            side: const BorderSide(color: Color(0xFFF3C6CE)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.show_chart_rounded, size: 17),
                          label: Text(
                            'Lihat Buku KMS & Grafik WHO',
                            style: AppTextStyles.button.copyWith(
                              fontSize: 12,
                              color: const Color(0xFFD44D66),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricWhiteBox({
    required String label,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 10,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 3),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: AppTextStyles.captionRegular.copyWith(
                    fontSize: 10.5,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}