import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

/// Komponen navigasi halaman bernomor reusable dengan Smart Ellipsis.
///
/// Dirancang agar tetap rapi, bebas *RenderFlex overflow* di layar HP sempit
/// (`320dp–360dp`), serta mencegah ketukan ganda saat data sedang dimuat.
class PrevantaPaginationBar extends StatelessWidget {
  final int currentPage;
  final int lastPage;
  final int totalItems;
  final int fromItem;
  final int toItem;
  final String itemLabel;
  final bool isLoading;
  final ValueChanged<int> onPageSelected;

  const PrevantaPaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.totalItems,
    required this.fromItem,
    required this.toItem,
    required this.onPageSelected,
    this.itemLabel = 'data',
    this.isLoading = false,
  });

  /// Menghasilkan urutan token halaman (angka halaman atau `null` untuk ellipsis `…`).
  static List<int?> buildPageTokens(int currentPage, int lastPage) {
    if (lastPage <= 1) return const [1];
    final safeCurrent = currentPage.clamp(1, lastPage);

    if (lastPage <= 5) {
      return List<int?>.generate(lastPage, (i) => i + 1);
    }

    if (safeCurrent <= 3) {
      return [1, 2, 3, 4, null, lastPage];
    }

    if (safeCurrent >= lastPage - 2) {
      return [1, null, lastPage - 3, lastPage - 2, lastPage - 1, lastPage];
    }

    return [
      1,
      null,
      safeCurrent - 1,
      safeCurrent,
      safeCurrent + 1,
      null,
      lastPage,
    ];
  }

  void _handleSelect(int targetPage) {
    if (isLoading) return;
    if (targetPage < 1 || targetPage > lastPage) return;
    if (targetPage == currentPage) return;
    HapticFeedback.selectionClick();
    onPageSelected(targetPage);
  }

  @override
  Widget build(BuildContext context) {
    final safeLast = lastPage < 1 ? 1 : lastPage;
    final safeCurrent = currentPage.clamp(1, safeLast);
    final tokens = buildPageTokens(safeCurrent, safeLast);

    final bool canGoPrev = !isLoading && safeCurrent > 1;
    final bool canGoNext = !isLoading && safeCurrent < safeLast;

    final String summaryText = totalItems > 0 && fromItem > 0 && toItem >= fromItem
        ? 'Menampilkan $fromItem–$toItem dari $totalItems $itemLabel • Hal $safeCurrent/$safeLast'
        : 'Menampilkan $totalItems $itemLabel';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          summaryText,
          style: AppTextStyles.captionRegular.copyWith(
            fontSize: 11.5,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        if (safeLast > 1) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.slate200),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x060F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _NavArrowButton(
                    key: const ValueKey('pagination_prev'),
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Halaman sebelumnya',
                    enabled: canGoPrev,
                    onTap: () => _handleSelect(safeCurrent - 1),
                  ),
                  const SizedBox(width: 4),
                  for (var idx = 0; idx < tokens.length; idx++) ...[
                    if (tokens[idx] == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '…',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate400,
                          ),
                        ),
                      )
                    else
                      _PageNumberButton(
                        key: ValueKey('pagination_page_${tokens[idx]}'),
                        page: tokens[idx]!,
                        isActive: tokens[idx] == safeCurrent,
                        isLoading: isLoading && tokens[idx] == safeCurrent,
                        enabled: !isLoading,
                        onTap: () => _handleSelect(tokens[idx]!),
                      ),
                    if (idx < tokens.length - 1) const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 4),
                  _NavArrowButton(
                    key: const ValueKey('pagination_next'),
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Halaman berikutnya',
                    enabled: canGoNext,
                    onTap: () => _handleSelect(safeCurrent + 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  const _NavArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? const Color(0xFFF8FAFC) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 34,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: enabled ? AppColors.slate200 : const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: enabled ? AppColors.slate700 : const Color(0xFFCBD5E1),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageNumberButton extends StatelessWidget {
  final int page;
  final bool isActive;
  final bool isLoading;
  final bool enabled;
  final VoidCallback onTap;

  const _PageNumberButton({
    super.key,
    required this.page,
    required this.isActive,
    required this.isLoading,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.primaryDark : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled && !isActive ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? AppColors.primaryDark : AppColors.slate200,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  '$page',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    color: isActive
                        ? Colors.white
                        : (enabled ? AppColors.slate700 : AppColors.slate400),
                  ),
                ),
        ),
      ),
    );
  }
}
