import 'package:flutter/material.dart';

import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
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
  static const primary = Color(0xFFD95D76);
  static const primaryDark = Color(0xFFA63A55);
  static const primarySoft = Color(0xFFFFF1F3);
  static const primaryBorder = Color(0xFFF6C9D2);

  static const textDark = Color(0xFF1E1B1C);
  static const textMuted = Color(0xFF7C7678);
  static const textHint = Color(0xFFB0AAAC);
  static const divider = Color(0xFFEDE7E8);

  static const green = Color(0xFF2E9E5B);
  static const greenDark = Color(0xFF1E7F45);
  static const greenSoft = Color(0xFFEFFAF3);
  static const greenBorder = Color(0xFFC6EBD4);

  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFFFBEA);
  static const amberBorder = Color(0xFFF6E3A1);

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

  const PrevantaAppBar({
    super.key,
    required this.namaPosyandu,
    this.jumlahNotifikasi = 0,
    this.onNotifikasiTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Kiri: Logo + Nama Posyandu (TETAP)
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.5),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AnakkuColors.primarySoft,
                        borderRadius: BorderRadius.circular(8.5),
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AnakkuColors.primaryDark,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Prevanta',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AnakkuColors.primaryDark,
                          letterSpacing: -0.2,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 11.5,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 2.5),
                          Flexible(
                            child: Text(
                              namaPosyandu,
                              style: const TextStyle(
                                color: AnakkuColors.textMuted,
                                fontSize: 10.5,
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

          // Bell Notifikasi (TETAP)
          GestureDetector(
            onTap: onNotifikasiTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4, right: 4),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 26,
                    color: AnakkuColors.textDark,
                  ),
                ),
                if (jumlahNotifikasi > 0)
                  Positioned(
                    right: -2,
                    top: -1,
                    child: Container(
                      width: 17,
                      height: 17,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AnakkuColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$jumlahNotifikasi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Avatar Profil 34x34 (Foto Profil real-time / fallback Inisial) + Dot Online → klik = popup logout
          ValueListenableBuilder<UserModel?>(
            valueListenable: AuthService.currentUserNotifier,
            builder: (context, currentUser, child) {
              final inisial = getInitialsFromName(currentUser?.nama, fallback: 'U');
              final photoUrl = currentUser?.orangTua?.resolvedFotoProfilUrl;

              return InkWell(
                onTap: () => showPrevantaLogoutDialog(context),
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8E8),
                        shape: BoxShape.circle,
                      ),
                      child: _buildUserPhotoOrInitial(
                        photoUrl: photoUrl,
                        initial: inisial,
                        size: 34,
                        fontSize: 14,
                      ),
                    ),
                    // Dot online hijau
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 8.5,
                        height: 8.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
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
    );
  }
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
    final cleanSapaan = sapaan.trim();
    final String greetingText = cleanSapaan.toLowerCase().startsWith('selamat datang')
        ? cleanSapaan
        : (cleanSapaan.startsWith(',') || cleanSapaan.startsWith(' ')
            ? 'Selamat Datang$cleanSapaan'
            : 'Selamat Datang, $cleanSapaan');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            AppColors.heroGradientStart,
            AppColors.heroGradientMid,
            AppColors.heroGradientEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.heroGradientStart.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Ornamen Lingkaran 1 (Top Right Glow)
            Positioned(
              top: -35,
              right: -25,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            // Ornamen Lingkaran 2 (Floating Inner)
            Positioned(
              top: 30,
              right: 35,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            // Watermark Ikon Samar (Health & Posyandu)
            Positioned(
              right: 14,
              bottom: -8,
              child: Icon(
                Icons.health_and_safety_rounded,
                size: 110,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),

            // Konten Utama
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Portal Elegan
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Portal Mandiri Keluarga Sehat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sapaan & Nama
                  Text(
                    greetingText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtitle
                  const Text(
                    'Pantau tumbuh kembang, KMS WHO, dan jadwal posyandu buah hati dari genggaman Anda.',
                    style: TextStyle(
                      color: Color(0xF2FFFFFF),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Glassmorphic Date Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 13.5,
                          color: Color(0xFFFDE8E8),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tanggal,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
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
    this.badgeBackground = const Color(0xFFEFEAEA),
    this.badgeColor = AnakkuColors.textMuted,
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
                width: 6,
                height: 20,
                decoration: BoxDecoration(
                  color: AnakkuColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AnakkuColors.textDark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: TextStyle(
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
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: AnakkuColors.textMuted,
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AnakkuColors.primaryBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AnakkuColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: AnakkuColors.primarySoft,
                  border: Border.all(color: AnakkuColors.primaryBorder),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.prioritasLabel,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.hariLagiLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AnakkuColors.textMuted,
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
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AnakkuColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            agenda.deskripsi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: AnakkuColors.textMuted,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AnakkuColors.divider),
          ),
          Row(
            children: [
              Container(
                width: 48,
                height: 52,
                decoration: BoxDecoration(
                  color: AnakkuColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      agenda.bulanSingkat,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      agenda.tanggalHari,
                      style: const TextStyle(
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
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      agenda.lokasi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AnakkuColors.textMuted,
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
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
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
                      color: const Color(0xFFFFE4E6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      article.tag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE11D48),
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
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
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      article.tanggalFormatted ?? '-',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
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
                    color: const Color(0xFFF1F5F9),
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Color(0xFF94A3B8),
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
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),

            // Deskripsi Singkat
            Text(
              article.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF64748B),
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
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE11D48),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: Color(0xFFE11D48),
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
              const Row(
                children: [
                  Icon(
                    Icons.newspaper_rounded,
                    color: Color(0xFFE11D48),
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Edukasi Terpopuler',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onSelengkapnyaTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Selengkapnya',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: Color(0xFFE11D48),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Tips gizi seimbang, stimulasi perkembangan, serta panduan kesehatan terkini.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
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
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 40,
                    color: Color(0xFFCBD5E1),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Belum Ada Materi Edukasi Aktif',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Materi edukasi baru ditampilkan selama periode 2 minggu setelah diunggah oleh kader posyandu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: onSelengkapnyaTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE11D48),
                      side: const BorderSide(color: Color(0xFFF6C9D2)),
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
