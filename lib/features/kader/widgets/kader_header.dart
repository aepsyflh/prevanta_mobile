import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';

class KaderHeader extends StatelessWidget {
  final double horizontalPadding;
  final String? posyanduName;
  final String? initials;

  const KaderHeader({
    super.key,
    required this.horizontalPadding,
    this.posyanduName,
    this.initials,
  });

  void _showLogoutDialog(BuildContext context) {
    final currentUser = AuthService.currentUser;
    final userName = currentUser?.nama ?? 'Pengguna';
    final userRole = (currentUser?.role ?? 'Kader').toUpperCase();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar besar di modal
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFFDE8E8),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryDark.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  userName.isNotEmpty ? userName.trim()[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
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
              maxLines: 1,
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
                userRole,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Divider
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 14),

            // Teks Konfirmasi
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
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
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

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.currentUser;
    final effectiveInitials = initials ??
        (currentUser?.nama.isNotEmpty == true
            ? currentUser!.nama.trim()[0].toUpperCase()
            : 'S');
    final effectiveLocation = posyanduName ??
        ( 'Posyandu jambu 77 ');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo & Prevanta Title + Alamat di sampingnya (Sesuai Mockup)
          Row(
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
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primaryDark,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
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
                      Text(
                        effectiveLocation.trim(),
                        style: AppTextStyles.captionMedium.copyWith(
                          color: const Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Profile Avatar dengan Inisial & Indikator Online (Klik untuk Logout)
          InkWell(
            onTap: () => _showLogoutDialog(context),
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
                        color: AppColors.primaryDark.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      effectiveInitials,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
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
                      border: Border.all(
                        color: Colors.white,
                        width: 1.8,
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
}

class KaderHeroWelcomeCard extends StatelessWidget {
  final double horizontalPadding;
  final bool isCompact;
  final String? userName;
  final String? userRole;
  final String? dateText;

  const KaderHeroWelcomeCard({
    super.key,
    required this.horizontalPadding,
    required this.isCompact,
    this.userName,
    this.userRole,
    this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.currentUser;
    final effectiveName = userName ?? currentUser?.nama;
    final effectiveRole = (userRole ?? currentUser?.role ?? 'kader').toLowerCase();

    final roleLabel = effectiveRole == 'bidan' ? 'Bidan' : 'Kader';
    final greetingName = effectiveName != null && effectiveName.trim().isNotEmpty
        ? '$roleLabel $effectiveName'
        : roleLabel;

    final subtitleText = effectiveRole == 'bidan'
        ? 'Pantau rekapitulasi data stunting balita di Posyandu, yuk!'
        : 'Pantau pertumbuhan balita di Posyandu, yuk!';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Halo, $greetingName!',
                  style: AppTextStyles.h1.copyWith(
                    fontSize: isCompact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitleText,
                  style: AppTextStyles.bodyRegular.copyWith(
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Ilustrasi hero-anakku.png dengan Backdrop Pastel Organik khas Mockup
          SizedBox(
            width: isCompact ? 145 : 180,
            height: isCompact ? 130 : 155,
            child: Stack(
              alignment: Alignment.centerRight,
              clipBehavior: Clip.none,
              children: [
                // Backdrop lingkaran/oval pastel pink di belakang figur ibu & anak
                Positioned(
                  right: -6,
                  bottom: 2,
                  child: Container(
                    width: isCompact ? 115 : 140,
                    height: isCompact ? 115 : 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFDFE7).withValues(alpha: 0.9),
                          const Color(0xFFFDE5EC).withValues(alpha: 0.75),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),

                // Aksen garis ceria (sparkles / dashes) di kiri atas ilustrasi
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
                            color: const Color(0xFFE2536F).withValues(alpha: 0.75),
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
                            color: const Color(0xFFE2536F).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Gambar hero-anakku.png
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/hero-anakku.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(
                        Icons.child_care_rounded,
                        color: Color(0xFFBE3455),
                        size: 54,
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
}
