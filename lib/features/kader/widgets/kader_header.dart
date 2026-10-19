import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class KaderHeader extends StatelessWidget {
  final double horizontalPadding;

  const KaderHeader({super.key, required this.horizontalPadding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Posyandu Location Pill
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/logo_prevanta.png',
                height: 55,
                fit: BoxFit.contain,
                semanticLabel: 'Prevanta',
                errorBuilder: (context, error, stackTrace) => Text(
                  'PREVANTA',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.primaryDark,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Posyandu Jambu 77 - Desa Rowo Indah',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    color: Colors.white,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),

          // Notification & Profile Icons
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textDark,
                      size: 26,
                    ),
                    visualDensity: VisualDensity.compact,
                    splashRadius: 22,
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Center(
                        child: Text(
                          '3',
                          style: AppTextStyles.badge.copyWith(
                            color: Colors.white,
                            fontSize: 9.5,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 22,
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
