import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class JadwalRekomendasiChips extends StatelessWidget {
  final List<String> items;
  final ValueChanged<String> onSelected;

  const JadwalRekomendasiChips({
    super.key,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rekomendasi Cepat:',
          style: AppTextStyles.captionSemiBold.copyWith(
            fontSize: 11,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((text) {
            return InkWell(
              onTap: () {
                final cleanText = text.replaceFirst('+ ', '');
                onSelected(cleanText);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  text,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
