import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

class BidanDashboardScreen extends StatelessWidget {
  const BidanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Dasbor Bidan Pembina',
          style: AppTextStyles.h3,
        ),
        backgroundColor: AppColors.card,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services_outlined,
                  size: 36,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dasbor Bidan Pembina',
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: 8),
              Text(
                'Modul monitoring stunting tingkat puskesmas dan verifikasi rujukan kader posyandu.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyRegular,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
