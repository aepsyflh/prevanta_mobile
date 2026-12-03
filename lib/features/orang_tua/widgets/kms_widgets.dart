// File: lib/features/orang_tua/widgets/kms_widgets.dart
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';
import '../models/kms_model.dart';

BoxDecoration kmsCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFF0E5EB)),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDarkDeep.withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );

Color kmsStatusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('sangat pendek') ||
      s.contains('sangat kurus') ||
      s.contains('gizi buruk')) {
    return AppColors.red;
  }
  if (s.contains('pendek') || s.contains('kurang') || s.contains('kurus')) {
    return AppColors.amber;
  }
  if (s.contains('normal') || s.contains('baik')) {
    return AppColors.green;
  }
  return AppColors.primaryDark;
}

// ─────────────────────────────────────────────────────────────
// 1. BREADCRUMB & TOP BAR (Seragam dengan KaderProfilBalitaPage)
// ─────────────────────────────────────────────────────────────
class KmsBreadcrumbBar extends StatelessWidget {
  final VoidCallback onKembali;

  const KmsBreadcrumbBar({
    super.key,
    required this.onKembali,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onKembali,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF0E5EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.slate700,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              InkWell(
                onTap: onKembali,
                child: Text(
                  'Dashboard',
                  style: AppTextStyles.captionMedium.copyWith(
                    fontSize: 12.5,
                    color: AppColors.slate500,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '/',
                  style: TextStyle(fontSize: 12, color: AppColors.slate400),
                ),
              ),
              Flexible(
                child: Text(
                  'Profil & KMS Balita',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDarkDeep,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class KmsTopBar extends StatelessWidget {
  final VoidCallback onKembali;
  final String posyanduNama;

  const KmsTopBar({
    super.key,
    required this.onKembali,
    required this.posyanduNama,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white,
      child: Row(
        children: [
          TextButton.icon(
            onPressed: onKembali,
            icon: const Icon(Icons.chevron_left, size: 22),
            label: const Text(
              'Kembali',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryDark,
              padding: EdgeInsets.zero,
            ),
          ),
          const Spacer(),
          const Icon(Icons.place_outlined, size: 14, color: AppColors.green),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              posyanduNama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionMedium.copyWith(
                color: AppColors.greenDark,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 2. KARTU PROFIL BALITA (Desain Seragam dengan Kader/Bidan)
// ─────────────────────────────────────────────────────────────
class KmsProfileCard extends StatelessWidget {
  final KmsPageModel data;

  const KmsProfileCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final pengukuran = data.pengukuranTerakhir;
    final status = pengukuran?.statusPertumbuhan ?? 'Normal';
    final initial = getInitialsFromName(data.nama);
    final isLakiLaki = data.isLakiLaki;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: kmsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Avatar, Nama, ID Balita & Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar lingkaran khas Prevanta dengan inisial otomatis & badge gender
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF9B2A4A),
                      shape: BoxShape.circle,
                      image: data.fotoProfil != null &&
                              data.fotoProfil!.isNotEmpty
                          ? DecorationImage(
                              image: data.fotoProfil!.startsWith('assets/')
                                  ? AssetImage(data.fotoProfil!) as ImageProvider
                                  : NetworkImage(data.fotoProfil!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: (data.fotoProfil == null || data.fotoProfil!.isEmpty)
                        ? Center(
                            child: Text(
                              initial,
                              style: TextStyle(
                                fontSize: initial.length > 1 ? 17 : 20,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: initial.length > 1 ? 0.5 : 0,
                              ),
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isLakiLaki
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFEC4899),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          isLakiLaki ? 'L' : 'P',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nama,
                      style: AppTextStyles.bodySemiBold.copyWith(
                        fontSize: 14.5,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID Balita: ${data.kodeBalita}',
                      style: AppTextStyles.captionRegular.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    KmsStatusBadge(status: status),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.borderSoft),
          ),

          // Grid 2 Kolom Data Identitas Balita
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _KmsProfileField(label: 'NIK', value: data.nik),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KmsProfileField(
                  label: 'Tgl Lahir & Usia',
                  value:
                      '${data.tanggalLahirLabel} (${data.usiaSekarangLabel})',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _KmsProfileField(
                  label: 'Nama Orang Tua',
                  value: data.namaOrangTua,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KmsProfileField(
                  label: 'Domisili',
                  value: data.domisili,
                ),
              ),
            ],
          ),

          // Alert Tindak Lanjut jika ada rekomendasi khusus / stunting
          if (pengukuran != null &&
              (pengukuran.tone != 'ok' ||
                  pengukuran.tindakLanjut.isNotEmpty)) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pengukuran.tone == 'danger'
                    ? AppColors.redTint
                    : AppColors.amberTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: pengukuran.tone == 'danger'
                      ? AppColors.redBorder
                      : const Color(0xFFFDE68A),
                ),
              ),
              child: Text(
                'Status Tindak Lanjut: ${pengukuran.tindakLanjut}',
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: pengukuran.tone == 'danger'
                      ? AppColors.red
                      : AppColors.amber,
                  height: 1.4,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KmsProfileField extends StatelessWidget {
  final String label;
  final String value;
  const _KmsProfileField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.captionRegular.copyWith(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.captionMedium.copyWith(
              fontSize: 11,
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────
// 3. BADGE STATUS & VERIFIKASI
// ─────────────────────────────────────────────────────────────
class KmsStatusBadge extends StatelessWidget {
  final String status;
  const KmsStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = kmsStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Text(
        status,
        style: AppTextStyles.captionSemiBold.copyWith(
          fontSize: 9.5,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class KmsVerificationBadge extends StatelessWidget {
  final bool verified;
  const KmsVerificationBadge({super.key, required this.verified});

  @override
  Widget build(BuildContext context) {
    final color = verified ? AppColors.greenDark : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: verified ? AppColors.greenTint : AppColors.amberTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.verified_rounded : Icons.schedule_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            verified ? 'Verif Bidan' : 'Menunggu',
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 9,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 4. PILL SWITCHER TABS RIWAYAT
// ─────────────────────────────────────────────────────────────
class KmsHistoryTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const KmsHistoryTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EDF2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _HistoryTabButton(
              title: 'Pengukuran Antropometri',
              icon: Icons.bar_chart_rounded,
              selected: selectedIndex == 0,
              onTap: () => onTabChanged(0),
            ),
          ),
          Expanded(
            child: _HistoryTabButton(
              title: 'Imunisasi & Vit',
              icon: Icons.vaccines_outlined,
              selected: selectedIndex == 1,
              onTap: () => onTabChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTabButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _HistoryTabButton({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? AppColors.primaryDark : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 10.5,
                color: selected ? AppColors.primaryDark : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 5. KARTU RIWAYAT PENGUKURAN (Desain Seragam dengan Kader/Bidan)
// ─────────────────────────────────────────────────────────────
class KmsMeasurementCard extends StatelessWidget {
  final KmsMeasurementModel item;
  const KmsMeasurementCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final statusColor = kmsStatusColor(item.statusPertumbuhan);
    final String zScoreStr = item.zScore != null
        ? '${item.zScore! > 0 ? '+' : ''}${item.zScore!.toStringAsFixed(2)} SD'
        : item.statusPertumbuhan;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: kmsCardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primaryDark,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pemeriksaan ${item.usiaLabel}',
                      style: AppTextStyles.bodySemiBold.copyWith(
                        fontSize: 12.5,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '${item.tanggal} • Posyandu',
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              KmsVerificationBadge(verified: item.isVerified),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.borderSoft),
          ),
          Row(
            children: [
              Expanded(
                child: _KmsMetricTile(
                  label: 'Tinggi (TB)',
                  value: item.tinggiBadan.toStringAsFixed(1),
                  unit: 'cm',
                  note: zScoreStr,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KmsMetricTile(
                  label: 'Berat (BB)',
                  value: item.beratBadan.toStringAsFixed(2),
                  unit: 'kg',
                  note: item.bbBadge,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _KmsMetricTile(
                  label: 'LiLA',
                  value: item.lila.toStringAsFixed(1),
                  unit: 'cm',
                  note: item.lilaBadge,
                  color: item.lilaTone == 'danger'
                      ? AppColors.red
                      : (item.lilaTone == 'warning'
                          ? AppColors.amber
                          : AppColors.green),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KmsMetricTile(
                  label: 'Lingkar Kepala',
                  value: item.lingkarKepala.toStringAsFixed(1),
                  unit: 'cm',
                  note: item.lkBadge,
                  color: AppColors.greenDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KmsMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String note;
  final Color color;

  const _KmsMetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color == AppColors.red
              ? const Color(0xFFFFF5F6)
              : const Color(0xFFF7F9FB),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: color == AppColors.red
                ? AppColors.redBorder
                : AppColors.borderSoft,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: AppTextStyles.bodySemiBold.copyWith(
                      fontSize: 16,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: AppTextStyles.captionRegular.copyWith(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 9,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────
// 6. KARTU RIWAYAT IMUNISASI & VITAMIN (Desain Seragam dengan Kader/Bidan)
// ─────────────────────────────────────────────────────────────
class KmsServiceHistoryCard extends StatelessWidget {
  final KmsImmunizationRecordModel item;
  const KmsServiceHistoryCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final isImunisasi = item.tipe.toLowerCase() == 'imunisasi';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: kmsCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isImunisasi
                  ? AppColors.primaryLight
                  : AppColors.greenTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isImunisasi
                  ? Icons.vaccines_outlined
                  : Icons.medication_outlined,
              size: 20,
              color: isImunisasi
                  ? AppColors.primaryDark
                  : AppColors.greenDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: AppTextStyles.bodySemiBold.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.tanggal} • ${item.usiaLabel} • ${item.petugas}',
                  style: AppTextStyles.captionRegular.copyWith(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.greenTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              item.status,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 9.5,
                color: AppColors.greenDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 7. KARTU CATATAN PENYULUHAN & PENDAMPINGAN
// ─────────────────────────────────────────────────────────────
class KmsCounselingCard extends StatelessWidget {
  final KmsMeasurementModel? pengukuran;

  const KmsCounselingCard({super.key, required this.pengukuran});

  @override
  Widget build(BuildContext context) {
    final String catatan = (pengukuran?.catatanPenyuluhan != null &&
            pengukuran!.catatanPenyuluhan!.isNotEmpty)
        ? pengukuran!.catatanPenyuluhan!
        : 'Belum ada catatan penyuluhan atau pendampingan khusus pada pemeriksaan terakhir.';
    final String konselor = pengukuran?.konselor ?? 'Bidan Desa';
    final String pendamping = pengukuran?.pendamping ?? 'Kader Posyandu';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: kmsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 17,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan Penyuluhan & Pendampingan',
                      style: AppTextStyles.bodySemiBold.copyWith(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Log konseling gizi dan kepatuhan PMT berkala',
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catatan,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.textDark,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: AppColors.borderSoft),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                              children: [
                                const TextSpan(text: 'Konselor: '),
                                TextSpan(
                                  text: konselor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                              children: [
                                const TextSpan(text: 'Pendamping: '),
                                TextSpan(
                                  text: pendamping,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: AppColors.greenDark,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Kohort\nPosyandu',
                          style: TextStyle(
                            fontSize: 9,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.greenDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
