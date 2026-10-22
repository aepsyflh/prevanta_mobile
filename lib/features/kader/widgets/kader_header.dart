import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class KaderHeader extends StatelessWidget {
  final double horizontalPadding;
  final String posyanduName;
  final String initials;

  const KaderHeader({
    super.key,
    required this.horizontalPadding,
    this.posyanduName = 'Posyandu Mawar Melati · RW 03',
    this.initials = 'S',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo & Prevanta Title + Alamat di sampingnya
          Row(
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
                  semanticLabel: 'Prevanta',
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8.5),
                    ),
                    child: const Icon(
                      Icons.child_care,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Prevanta',
                    style: AppTextStyles.h2.copyWith(
                      color: AppColors.primaryDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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
                      Text(
                        posyanduName,
                        style: AppTextStyles.captionMedium.copyWith(
                          color: AppColors.textBody,
                          fontSize: 10.5,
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

          // Profile Avatar dengan Inisial & Indikator Online
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFFDE8E8),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.primaryDark,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 8.5,
                  height: 8.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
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
}

class KaderHeroWelcomeCard extends StatelessWidget {
  final double horizontalPadding;
  final bool isCompact;

  const KaderHeroWelcomeCard({
    super.key,
    required this.horizontalPadding,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primaryDarkDeep,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x355E1C31),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(
            'Selamat Datang,\nKader Ibu Siti Rahayu!',
            style: AppTextStyles.h1.copyWith(
              color: Colors.white,
              fontSize: isCompact ? 18 : 20,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kelola pencatatan antropometri serta pantau status gizi balita terpadu hari ini.',
            style: AppTextStyles.bodyRegular.copyWith(
              color: const Color(0xE0FFFFFF),
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Color(0xE6FFFFFF),
              ),
              const SizedBox(width: 6),
              Text(
                'Kamis, 24 Oktober 2025',
                style: AppTextStyles.captionMedium.copyWith(
                  color: const Color(0xE6FFFFFF),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
