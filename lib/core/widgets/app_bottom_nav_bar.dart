import 'package:flutter/material.dart';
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
        AppNavItem(icon: Icons.home_rounded, label: 'Dashboard'),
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

  /// Factory helper untuk Navigasi Orang Tua (4 Tab: Dashboard, Riwayat, Edukasi, Profil)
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
        AppNavItem(icon: Icons.history_rounded, label: 'Riwayat'),
        AppNavItem(icon: Icons.menu_book_rounded, label: 'Edukasi'),
        AppNavItem(icon: Icons.person_rounded, label: 'Profil'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F0F172A), // Neutral soft clinical shadow
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = currentIndex == index;
            final color = isSelected ? const Color(0xFFBE3455) : const Color(0xFF64748B);

            return InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(20),
              splashColor: const Color(0x12BE3455),
              highlightColor: Colors.transparent,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(
                  horizontal: isSelected ? 12 : 8,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFF8FAFC) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? Border.all(color: const Color(0xFFE2E8F0), width: 1)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      color: color,
                      size: isSelected ? 22 : 21,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      style: AppTextStyles.captionSemiBold.copyWith(
                        fontSize: 10.5,
                        color: color,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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