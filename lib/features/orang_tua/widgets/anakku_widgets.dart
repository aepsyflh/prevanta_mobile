import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';
import 'package:prevanta_mobile/features/orang_tua/models/article_model.dart';
import 'package:prevanta_mobile/features/widgets/edukasi_card.dart';
import '../models/anakku_model.dart';

class AnakkuColors {
  AnakkuColors._();

  static const background = Color(0xFFFAF7F2);
  static const primary = AppColors.primaryDarkDeep;
  static const primaryDark = AppColors.primaryDark;
  static const primarySoft = AppColors.softRoseTint;
  static const primaryBorder = AppColors.softRoseBorder;

  static const textDark = AppColors.judulhalaman;
  static const textMuted = AppColors.slate500;
  static const textHint = AppColors.slate400;
  static const divider = AppColors.slate200;

  static const green = AppColors.green;
  static const greenDark = AppColors.greenDark;
  static const greenSoft = AppColors.greenTint;
  static const greenBorder = AppColors.greenBorder;

  static const amber = AppColors.amber;
  static const amberSoft = AppColors.amberTint;
  static const amberBorder = AppColors.amberBorder;

  static const avatarLaki = Color(0xFFFFF4C2);
  static const avatarPerempuan = Color(0xFFFFE3E8);
}

/// Warna berdasarkan level dari API: 'danger' | 'warning' | 'ok'.
class LevelStyle {
  final Color aksen;
  final Color soft;
  final Color border;
  final Color chipBg;
  final Color chipText;

  const LevelStyle({
    required this.aksen,
    required this.soft,
    required this.border,
    required this.chipBg,
    required this.chipText,
  });

  static LevelStyle dari(String level) {
    switch (level) {
      case 'danger':
        return const LevelStyle(
          aksen: AnakkuColors.primary,
          soft: AnakkuColors.primarySoft,
          border: AnakkuColors.primaryBorder,
          chipBg: Color(0xFFFFE0E6),
          chipText: AnakkuColors.primaryDark,
        );
      case 'warning':
        return const LevelStyle(
          aksen: Color(0xFFF59E0B),
          soft: AnakkuColors.amberSoft,
          border: AnakkuColors.amberBorder,
          chipBg: Color(0xFFFFF0C2),
          chipText: AnakkuColors.amber,
        );
      default:
        return const LevelStyle(
          aksen: AnakkuColors.green,
          soft: AnakkuColors.greenSoft,
          border: AnakkuColors.greenBorder,
          chipBg: Color(0xFFD7F2E0),
          chipText: AnakkuColors.greenDark,
        );
    }
  }
}

/// Helper lingkaran avatar foto profil orang tua dengan fallback huruf inisial.
Widget _buildUserPhotoOrInitial({
  required String? photoUrl,
  required String initial,
  required double size,
  required double fontSize,
}) {
  Widget fallback() => Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: AnakkuColors.primaryDark,
          ),
        ),
      );

  if (photoUrl != null && photoUrl.trim().isNotEmpty) {
    return ClipOval(
      child: Image.network(
        photoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback(),
      ),
    );
  }

  return fallback();
}

/// Dialog konfirmasi Keluar Akun terpusat (dipakai oleh PrevantaAppBar & halaman Profil).
void showPrevantaLogoutDialog(BuildContext context) {
  final currentUser = AuthService.currentUser;
  final userName = (currentUser?.nama.trim().isNotEmpty == true)
      ? currentUser!.nama.trim()
      : 'Orang Tua';
  final rawRole = (currentUser?.role.trim().isNotEmpty == true)
      ? currentUser!.role.trim()
      : 'Orang Tua';
  final roleLabel = rawRole.replaceAll('_', ' ').toUpperCase();
  final photoUrl = currentUser?.orangTua?.resolvedFotoProfilUrl;
  final initial = getInitialsFromName(userName, fallback: 'U');

  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar besar 60x60 di modal (foto profil / fallback inisial)
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8E8),
              shape: BoxShape.circle,
              border: Border.all(
                color: AnakkuColors.primaryDark.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: _buildUserPhotoOrInitial(
              photoUrl: photoUrl,
              initial: initial,
              size: 60,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 14),

          // Nama & Role
          Text(
            userName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              roleLabel,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 18),

          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 14),

          const Text(
            'Apakah Anda yakin ingin keluar dari akun ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 42,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await AuthService().logout();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.login,
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: const Text(
                    'Keluar',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AnakkuColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class PrevantaAppBar extends StatelessWidget {
  final String namaPosyandu;
  final int jumlahNotifikasi;
  final VoidCallback? onNotifikasiTap;
  final double horizontalPadding;

  const PrevantaAppBar({
    super.key,
    required this.namaPosyandu,
    this.jumlahNotifikasi = 0,
    this.onNotifikasiTap,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Kiri: Logo dalam lingkaran pink + Prevanta + lokasi (seragam dengan KaderHeader)
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryDark.withValues(alpha: 0.15),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                        semanticLabel: 'Prevanta',
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primaryDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Prevanta',
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.primaryDark,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2.5),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 12,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              namaPosyandu.trim(),
                              style: AppTextStyles.captionMedium.copyWith(
                                color: AppColors.slate500,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                height: 1.15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Kanan: Bell Notifikasi + Avatar Profil
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: onNotifikasiTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.slate200,
                            width: 1,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x060F172A),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          size: 20,
                          color: AppColors.judulhalaman,
                        ),
                      ),
                      if (jumlahNotifikasi > 0)
                        Positioned(
                          right: -3,
                          top: -3,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 17,
                              minHeight: 17,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryDarkDeep,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$jumlahNotifikasi',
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
                ),
              ),
              const SizedBox(width: 10),

              // Avatar Profil 36x36 (Foto Profil real-time / fallback Inisial) + Dot Online
              ValueListenableBuilder<UserModel?>(
                valueListenable: AuthService.currentUserNotifier,
                builder: (context, currentUser, child) {
                  final inisial =
                      getInitialsFromName(currentUser?.nama, fallback: 'U');
                  final photoUrl =
                      currentUser?.orangTua?.resolvedFotoProfilUrl;

                  return InkWell(
                    onTap: () => showPrevantaLogoutDialog(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE8EC),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFF7CBD4),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryDark
                                    .withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: _buildUserPhotoOrInitial(
                            photoUrl: photoUrl,
                            initial: inisial,
                            size: 36,
                            fontSize: 15,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _greetingByHour(int hour) {
  if (hour >= 4 && hour < 11) return 'Selamat Pagi';
  if (hour >= 11 && hour < 15) return 'Selamat Siang';
  if (hour >= 15 && hour < 19) return 'Selamat Sore';
  return 'Selamat Malam';
}

class WelcomeBanner extends StatelessWidget {
  final String tanggal;
  final String sapaan;

  const WelcomeBanner({
    super.key,
    required this.tanggal,
    this.sapaan = 'Bunda & Ayah!',
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 380;

    final cleanSapaan = sapaan
        .trim()
        .replaceFirst(
          RegExp(r'^selamat\s+datang[,!\s]*', caseSensitive: false),
          '',
        )
        .trim();
    final displaySapaan =
        cleanSapaan.isEmpty ? 'Bunda & Ayah!' : cleanSapaan;
    final greetingTime = _greetingByHour(DateTime.now().hour);

    final double imgWidth = isCompact ? 130.0 : 156.0;
    final double imgHeight = isCompact ? 116.0 : 138.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Kolom teks kiri (identik dengan KaderHeroWelcomeCard)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Chip tanggal
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF2F4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFFF0C0CA),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.today_rounded,
                      size: 11,
                      color: AppColors.primaryDarkDeep,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        tanggal,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDarkDeep,
                          letterSpacing: 0.1,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // 2. Greeting time
              Text(
                '$greetingTime,',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slate500,
                  height: 1.15,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 2),

              // 3. Nama besar
              Text(
                displaySapaan,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isCompact ? 20 : 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.judulhalaman,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),

              // 4. Subtitle
              Text(
                'Pantau tumbuh kembang & jadwal posyandu si kecil, yuk!',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.slate500,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Ilustrasi kanan (sama persis dengan KaderHeroWelcomeCard)
        SizedBox(
          width: imgWidth,
          height: imgHeight,
          child: Stack(
            alignment: Alignment.centerRight,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -6,
                bottom: 2,
                child: Container(
                  width: isCompact ? 112 : 134,
                  height: isCompact ? 112 : 134,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFFDFE7).withValues(alpha: 0.35),
                        const Color(0xFFFDE5EC).withValues(alpha: 0.3),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 6,
                top: 14,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.rotate(
                      angle: -0.4,
                      child: Container(
                        width: 2.5,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Transform.rotate(
                      angle: 0.25,
                      child: Container(
                        width: 2.5,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Image.asset(
                  'assets/images/hero-anakku.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.child_care_rounded,
                      color: AppColors.primaryDarkDeep,
                      size: 54,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final String badge;
  final bool denganGarisAksen;
  final Color badgeBackground;
  final Color badgeColor;

  const SectionHeader({
    super.key,
    required this.judul,
    required this.badge,
    this.subjudul,
    this.denganGarisAksen = false,
    this.badgeBackground = const Color(0xFFFDECEF),
    this.badgeColor = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (denganGarisAksen) ...[
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primaryDarkDeep,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                judul,
                style: AppTextStyles.sectionHeader.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.judulhalaman,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF8CCD7),
                  width: 0.8,
                ),
              ),
              child: Text(
                badge,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: badgeColor,
                ),
              ),
            ),
          ],
        ),
        if (subjudul != null) ...[
          const SizedBox(height: 6),
          Text(
            subjudul!,
            style: AppTextStyles.pageSubtitle.copyWith(
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class AgendaCard extends StatelessWidget {
  final AgendaPosyanduModel agenda;
  final double width;

  const AgendaCard({super.key, required this.agenda, required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softRoseTint,
                  border: Border.all(color: AppColors.softRoseBorder),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.prioritasLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDarkDeep,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.hariLagiLabel,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            agenda.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sectionHeader.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.judulhalaman,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            agenda.deskripsi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 11.5,
              height: 1.4,
              color: AppColors.slate500,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.slate200),
          ),
          Row(
            children: [
              Container(
                width: 48,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryDarkDeep,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      agenda.bulanSingkat,
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      agenda.tanggalHari,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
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
                      agenda.waktuLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySemiBold.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.judulhalaman,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      agenda.lokasi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 11,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kotak hasil pengukuran terakhir (PB/TB, BB, LILA).
class PengukuranBox extends StatelessWidget {
  final BalitaAnakkuModel anak;

  const PengukuranBox({super.key, required this.anak});

  @override
  Widget build(BuildContext context) {
    final style = LevelStyle.dari(anak.level);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: style.soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: style.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 14,
                    color: style.aksen,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    anak.tanggalUkur,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AnakkuColors.textMuted,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: style.chipBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    anak.statusPertumbuhan,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: style.chipText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TileUkur(
                  label: 'PB / TB',
                  nilai: anak.pbTb.toString(),
                  satuan: 'cm',
                  borderColor: style.border,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TileUkur(
                  label: 'BB',
                  nilai: anak.bb.toString(),
                  satuan: 'kg',
                  borderColor: style.border,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TileUkur(
                  label: 'LILA',
                  nilai: anak.lila.toString(),
                  satuan: 'cm',
                  borderColor: style.border,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            anak.zScoreFootnote,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: style.chipText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TileUkur extends StatelessWidget {
  final String label;
  final String nilai;
  final String satuan;
  final Color borderColor;

  const _TileUkur({
    required this.label,
    required this.nilai,
    required this.satuan,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AnakkuColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: nilai,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.textDark,
                  ),
                ),
                TextSpan(
                  text: ' $satuan',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AnakkuColors.textMuted,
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

class PeringatanChip extends StatelessWidget {
  final String teks;
  final String? keterangan;
  final bool bahaya;

  const PeringatanChip({
    super.key,
    required this.teks,
    this.keterangan,
    this.bahaya = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaTeks = bahaya ? AnakkuColors.primaryDark : AnakkuColors.amber;
    final bg = bahaya ? AnakkuColors.primarySoft : AnakkuColors.amberSoft;
    final border = bahaya
        ? AnakkuColors.primaryBorder
        : AnakkuColors.amberBorder;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            bahaya
                ? Icons.warning_amber_rounded
                : Icons.local_hospital_outlined,
            size: 16,
            color: warnaTeks,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: teks,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: warnaTeks,
                    ),
                  ),
                  if (keterangan != null && keterangan!.isNotEmpty)
                    TextSpan(
                      text: '  •  $keterangan',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AnakkuColors.textHint,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class AnakCard extends StatelessWidget {
  final BalitaAnakkuModel anak;
  final VoidCallback? onTap;
  final VoidCallback? onLihatKms;
  final bool initiallyExpanded;

  const AnakCard({
    super.key,
    required this.anak,
    this.onTap,
    this.onLihatKms,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return BalitaMonitoringCard(
      item: anak.toMonitoringItem(),
      showActions: false,
      onLihatKms: onLihatKms ?? onTap,
      initiallyExpanded: initiallyExpanded,
    );
  }
}

/// Kartu Edukasi Terbaru / Terpopuler untuk Dashboard Orang Tua (Anakku).
/// Sesuai dengan desain web anakku.blade.php dan screenshot.
class EdukasiTerbaruCard extends StatelessWidget {
  final ArticleModel article;
  final double width;
  final VoidCallback? onTap;

  const EdukasiTerbaruCard({
    super.key,
    required this.article,
    required this.width,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final VoidCallback defaultAction =
        onTap ?? () => Navigator.pushReplacementNamed(context, AppRoutes.ortuEdukasi);

    return GestureDetector(
      onTap: defaultAction,
      child: Container(
        width: width,
        height: 330,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slate200, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Kategori Tag (kiri) & Tanggal (kanan)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softRoseTint,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.softRoseBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      article.tag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.primaryDarkDeep,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 13,
                      color: AppColors.slate400,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      article.tanggalFormatted ?? '-',
                      style: GoogleFonts.inter(
                        color: AppColors.slate400,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Gambar Cover
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  article.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.slate100,
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.slate400,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Judul
            Text(
              article.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionHeader.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.judulhalaman,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),

            // Deskripsi Singkat
            Text(
              article.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionRegular.copyWith(
                fontSize: 11.5,
                color: AppColors.slate500,
                height: 1.35,
              ),
            ),

            const Spacer(),

            // Footer: Selengkapnya → ke halaman Edukasi
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Selengkapnya',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDarkDeep,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: AppColors.primaryDarkDeep,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section Edukasi Terbaru dengan rentang waktu 2 minggu dan tombol Selengkapnya.
class EdukasiTerbaruSection extends StatelessWidget {
  final List<ArticleModel> articles;
  final VoidCallback onSelengkapnyaTap;

  const EdukasiTerbaruSection({
    super.key,
    required this.articles,
    required this.onSelengkapnyaTap,
  });

  @override
  Widget build(BuildContext context) {
    final lebarLayar = MediaQuery.of(context).size.width;
    final cardWidth = (lebarLayar * 0.72).clamp(255.0, 285.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Head
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.newspaper_rounded,
                    color: AppColors.primaryDarkDeep,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Edukasi Terpopuler',
                    style: AppTextStyles.sectionHeader.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.judulhalaman,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onSelengkapnyaTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softRoseTint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.softRoseBorder,
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Selengkapnya',
                        style: AppTextStyles.badge.copyWith(
                          fontSize: 11.5,
                          color: AppColors.primaryDarkDeep,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.primaryDarkDeep,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Tips gizi seimbang, stimulasi perkembangan, serta panduan kesehatan terkini.',
            style: AppTextStyles.pageSubtitle.copyWith(
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (articles.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 40,
                    color: Color(0xFFCBD5E1),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Belum Ada Materi Edukasi Aktif',
                    style: AppTextStyles.sectionHeader.copyWith(
                      fontSize: 14,
                      color: AppColors.judulhalaman,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Materi edukasi baru ditampilkan selama periode 2 minggu setelah diunggah oleh kader posyandu.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.captionRegular.copyWith(
                      fontSize: 11.5,
                      color: AppColors.slate500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: onSelengkapnyaTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryDarkDeep,
                      side: const BorderSide(color: AppColors.softRoseBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Lihat Semua Arsip Edukasi'),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 340,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: articles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, i) => EdukasiTerbaruCard(
                article: articles[i],
                width: cardWidth,
                onTap: () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.ortuEdukasi,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kartu empty state informatif ketika orang tua belum memiliki anak yang didaftarkan oleh kader.
class EmptyAnakCard extends StatelessWidget {
  final VoidCallback? onRefresh;
  final String title;
  final String subtitle;

  const EmptyAnakCard({
    super.key,
    this.onRefresh,
    this.title = 'Belum Ada Anak Terdaftar',
    this.subtitle =
        'Data buah hati Anda belum didaftarkan oleh kader Posyandu. Silakan hubungi kader Posyandu setempat untuk mendaftarkan data anak Anda.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AnakkuColors.primaryBorder),
        boxShadow: [
          BoxShadow(
            color: AnakkuColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AnakkuColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.child_care_rounded,
              size: 30,
              color: AnakkuColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AnakkuColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: AnakkuColors.textMuted,
            ),
          ),
          if (onRefresh != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text(
                'Muat Ulang Data',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AnakkuColors.primaryDark,
                side: const BorderSide(color: AnakkuColors.primaryBorder),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tampilan error standar saat data orang tua gagal dimuat dari server.
class OrtuErrorStateView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;

  const OrtuErrorStateView({
    super.key,
    this.title = 'Gagal Memuat Data',
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AnakkuColors.divider),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AnakkuColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 28,
                  color: AnakkuColors.primaryDark,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AnakkuColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AnakkuColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnakkuColors.primaryDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
