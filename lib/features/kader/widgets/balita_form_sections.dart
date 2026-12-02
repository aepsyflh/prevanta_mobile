import 'dart:io';
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

// ══════════════════════════════════════════════════════════════════
// 1. BalitaPhotoPickerSection
// ══════════════════════════════════════════════════════════════════
class BalitaPhotoPickerSection extends StatelessWidget {
  final File? selectedImage;
  final String? existingPhotoUrl;
  final bool removeExistingPhoto;
  final String initial;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const BalitaPhotoPickerSection({
    super.key,
    required this.selectedImage,
    this.existingPhotoUrl,
    this.removeExistingPhoto = false,
    required this.initial,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasExistingPhoto =
        existingPhotoUrl != null && !removeExistingPhoto;
    final bool hasPhoto = selectedImage != null || hasExistingPhoto;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Foto Profil Balita',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Opsional',
                  style: AppTextStyles.captionRegular.copyWith(
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Preview Avatar (72x72 Lingkaran)
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight,
                  border: Border.all(
                    color: AppColors.primaryDark,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: selectedImage != null
                      ? Image.file(
                          selectedImage!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        )
                      : (hasExistingPhoto)
                          ? Image.network(
                              existingPhotoUrl!,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              cacheWidth: 144,
                              cacheHeight: 144,
                              errorBuilder: (_, _, _) => Center(
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                ),
              ),
              const SizedBox(width: 16),

              // Tombol Pilih / Ubah & Hapus
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onPickImage,
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: Text(
                        hasPhoto ? 'Ubah Foto' : 'Pilih Foto Balita',
                        style: AppTextStyles.button.copyWith(
                          fontSize: 12,
                          color: AppColors.textDark,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textDark,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    if (hasPhoto)
                      TextButton.icon(
                        onPressed: onRemoveImage,
                        icon: const Icon(Icons.delete_outline,
                            size: 16, color: AppColors.red),
                        label: Text(
                          'Hapus',
                          style: AppTextStyles.captionSemiBold.copyWith(
                            color: AppColors.red,
                            fontSize: 12,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.help_outline,
                  size: 13, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Format JPG, PNG, WebP (Maks. 3MB). Jika kosong, avatar otomatis menggunakan inisial nama balita.',
                  style: AppTextStyles.captionRegular.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    height: 1.3,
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

// ══════════════════════════════════════════════════════════════════
// 2. BalitaOrtuSection
// ══════════════════════════════════════════════════════════════════
class BalitaOrtuSection extends StatelessWidget {
  final Map<String, String>? selectedOrtu;
  final TextEditingController searchController;
  final bool showDropdown;
  final bool isLoadingOrtu;
  final List<Map<String, String>> filteredOrtuList;
  final VoidCallback onSearchTap;
  final ValueChanged<Map<String, String>> onSelectOrtu;
  final VoidCallback onClearSelection;

  const BalitaOrtuSection({
    super.key,
    required this.selectedOrtu,
    required this.searchController,
    required this.showDropdown,
    required this.isLoadingOrtu,
    required this.filteredOrtuList,
    required this.onSearchTap,
    required this.onSelectOrtu,
    required this.onClearSelection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyles.h3.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              children: const [
                TextSpan(text: 'Orang Tua Terdaftar'),
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          if (selectedOrtu == null) ...[
            TextFormField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama orang tua...',
                prefixIcon: isLoadingOrtu
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => searchController.clear(),
                      )
                    : null,
              ),
              onTap: onSearchTap,
            ),
            const SizedBox(height: 8),

            if (showDropdown)
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: filteredOrtuList.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          isLoadingOrtu
                              ? 'Memuat daftar orang tua...'
                              : 'Tidak ditemukan',
                          style: AppTextStyles.captionRegular.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredOrtuList.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1, color: AppColors.borderSoft),
                        itemBuilder: (context, index) {
                          final ortu = filteredOrtuList[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primaryLight,
                              child: Text(
                                ortu['nama'] != null && ortu['nama']!.isNotEmpty
                                    ? ortu['nama']![0].toUpperCase()
                                    : 'O',
                                style: const TextStyle(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              ortu['nama'] ?? '',
                              style: AppTextStyles.bodyMedium,
                            ),
                            subtitle: (ortu['hubungan'] != null &&
                                    ortu['hubungan']!.isNotEmpty)
                                ? Text(
                                    ortu['hubungan']!,
                                    style: AppTextStyles.captionRegular,
                                  )
                                : null,
                            onTap: () => onSelectOrtu(ortu),
                          );
                        },
                      ),
              ),
          ],

          if (selectedOrtu != null)
            _buildSelectedCard(selectedOrtu!, onClearSelection),
        ],
      ),
    );
  }

  Widget _buildSelectedCard(
      Map<String, String> ortu, VoidCallback onClear) {
    final nama = ortu['nama'] ?? '';
    final initial = nama.isNotEmpty ? nama[0].toUpperCase() : 'O';
    final initial2 = (nama.split(' ').length > 1 && nama.split(' ')[1].isNotEmpty)
        ? nama.split(' ')[1][0].toUpperCase()
        : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primaryTint,
                child: Text(
                  initial + initial2,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            nama,
                            style: AppTextStyles.bodySemiBold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.greenTint,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.greenBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle,
                                  size: 11, color: AppColors.greenDark),
                              const SizedBox(width: 3),
                              Text(
                                'Terpilih',
                                style: AppTextStyles.badge.copyWith(
                                  fontSize: 10,
                                  color: AppColors.greenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if ((ortu['hubungan'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        ortu['hubungan']!,
                        style: AppTextStyles.captionRegular,
                      ),
                    ],
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.swap_horiz,
                    size: 16, color: AppColors.primaryDark),
                label: Text(
                  'Ganti',
                  style: AppTextStyles.captionSemiBold.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
            ],
          ),
          if ((ortu['nik'] ?? '').isNotEmpty) ...[
            const Divider(height: 16, color: AppColors.borderSoft),
            Row(
              children: [
                const Icon(Icons.credit_card,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  'NIK: ${ortu['nik']}',
                  style: AppTextStyles.captionRegular,
                ),
              ],
            ),
          ],
          if ((ortu['no_hp'] ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone_outlined,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  ortu['no_hp']!,
                  style: AppTextStyles.captionRegular,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// 3. BalitaGenderButton
// ══════════════════════════════════════════════════════════════════
class BalitaGenderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const BalitaGenderButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryDark : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.button.copyWith(
                color: isSelected ? Colors.white : AppColors.textDark,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
