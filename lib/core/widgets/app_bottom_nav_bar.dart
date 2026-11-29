import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class AppNavItem {
  final IconData icon;
  final String label;

  const AppNavItem({
    required this.icon,
    required this.label,
  });
}

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppNavItem> items;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  /// Factory helper untuk Navigasi Kader
  factory AppBottomNavBar.kader({
    Key? key,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return AppBottomNavBar(
      key: key,
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        AppNavItem(icon: Icons.home_rounded, label: 'Dasbor'),
        AppNavItem(icon: Icons.sentiment_satisfied_alt_rounded, label: 'Monitoring'),
        AppNavItem(icon: Icons.calendar_today_rounded, label: 'Jadwal'),
        AppNavItem(icon: Icons.menu_book_rounded, label: 'Edukasi'),
      ],
    );
  }

  /// Factory helper untuk Navigasi Bidan
  factory AppBottomNavBar.bidan({
    Key? key,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return AppBottomNavBar(
      key: key,
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        AppNavItem(icon: Icons.home_rounded, label: 'Dasbor'),
        AppNavItem(icon: Icons.sentiment_satisfied_alt_rounded, label: 'Monitoring'),
        AppNavItem(icon: Icons.verified_outlined, label: 'Verifikasi'),
      ],
    );
  }

  /// Factory helper untuk Navigasi Orang Tua (Sesuai Desain Figma)
  factory AppBottomNavBar.orangTua({
    Key? key,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return AppBottomNavBar(
      key: key,
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        AppNavItem(icon: Icons.home_rounded, label: 'Dashboard'),
        AppNavItem(icon: Icons.sentiment_satisfied_alt_rounded, label: 'Monitoring'),
        AppNavItem(icon: Icons.history_rounded, label: 'Riwayat'),
        AppNavItem(icon: Icons.menu_book_rounded, label: 'Edukasi'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(
          top: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = currentIndex == index;
            final color = isSelected ? AppColors.primaryDark : const Color(0xFF64748B);

            return InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item.icon, color: color, size: 22),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: AppTextStyles.captionSemiBold.copyWith(
                        fontSize: 11,
                        color: color,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isSelected ? 20 : 0,
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryDark : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}