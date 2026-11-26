import 'package:flutter/material.dart';
import 'anakku_widgets.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _ikon = [
    Icons.home_rounded,
    Icons.history_rounded,
    Icons.menu_book_outlined,
    Icons.person_outline_rounded,
  ];
  static const _ikonAktif = [
    Icons.home_rounded,
    Icons.history_rounded,
    Icons.menu_book_rounded,
    Icons.person_rounded,
  ];
  static const _label = ['Dashboard', 'Riwayat', 'Edukasi', 'Profil'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AnakkuColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < _ikon.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: i == currentIndex
                                ? AnakkuColors.primarySoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            i == currentIndex ? _ikonAktif[i] : _ikon[i],
                            size: 22,
                            color: i == currentIndex
                                ? AnakkuColors.primaryDark
                                : AnakkuColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _label[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: i == currentIndex
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: i == currentIndex
                                ? AnakkuColors.primaryDark
                                : AnakkuColors.textMuted,
                          ),
                        ),
                      ],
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