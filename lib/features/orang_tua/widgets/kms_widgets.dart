// File: lib/features/orang_tua/widgets/kms_widgets.dart
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';
import '../models/kms_model.dart';
import 'anakku_widgets.dart'; // Menggunakan AnakkuColors & LevelStyle yang sudah ada

// [TEMPEL BLOK 3A DI SINI: KmsBackButton]
class KmsBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const KmsBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AnakkuColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_left_rounded,
              size: 18,
              color: AnakkuColors.textDark,
            ),
            SizedBox(width: 4),
            Text(
              'Kembali ke Daftar Anakku',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AnakkuColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}




// [TEMPEL BLOK 3B DI SINI: KmsProfileCard]
class KmsProfileCard extends StatelessWidget {
  final KmsPageModel data;

  const KmsProfileCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final pengukuran = data.pengukuranTerakhir;
    final String tone = pengukuran?.tone ?? 'ok';
    final LevelStyle style = LevelStyle.dari(tone);
    final String tindakLanjutText = pengukuran?.tindakLanjut ??
        'Lakukan pengukuran pertama di Posyandu untuk memulai pemantauan.';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AnakkuColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Garis gradasi atas sesuai Figma
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFB83253),
                  Color(0xFFE15B64),
                  Color(0xFFF59E0B),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris Avatar + Nama & Tanggal Lahir
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(
                      builder: (context) {
                        final initial = getInitialsFromName(data.nama);
                        final isLakiLaki = data.isLakiLaki;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: const Color(0xFF9B2A4A),
                                shape: BoxShape.circle,
                                image: data.fotoProfil != null && data.fotoProfil!.isNotEmpty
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
                                          fontSize: initial.length > 1 ? 18 : 22,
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
                                width: 19,
                                height: 19,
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
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.nama,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AnakkuColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${data.tanggalLahirLabel} (${data.usiaSekarangLabel})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AnakkuColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Grid 2x2: Baris 1 (NIK BALITA & ID BALITA)
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoBox(
                        label: 'NIK BALITA',
                        value: data.nik,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildInfoBox(
                        label: 'ID BALITA',
                        value: data.kodeBalita,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Grid 2x2: Baris 2 (ORANG TUA / WALI & DOMISILI)
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoBox(
                        label: 'ORANG TUA / WALI',
                        value: data.namaOrangTua,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildInfoBox(
                        label: 'DOMISILI',
                        value: data.domisili,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Kotak Status Tindak Lanjut (Merah/Kuning/Hijau sesuai status)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: style.soft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: style.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: style.chipBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.priority_high_rounded,
                          size: 13,
                          color: style.chipText,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Status Tindak Lanjut: $tindakLanjutText',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            fontWeight: FontWeight.w800,
                            color: style.chipText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AnakkuColors.textHint,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AnakkuColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}




// [TEMPEL BLOK 3C DI SINI: KmsTabbedMeasurementCard & _MetricGridTile]
class KmsTabbedMeasurementCard extends StatelessWidget {
  final KmsMeasurementModel? pengukuran;
  final List<KmsImmunizationRecordModel> imunisasiList;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;

  const KmsTabbedMeasurementCard({
    super.key,
    required this.pengukuran,
    required this.imunisasiList,
    required this.selectedTabIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AnakkuColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pill Tab Switcher (Pengukuran Terakhir | Imunisasi & vitamin)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF8F5),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFF3E8E2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    index: 0,
                    icon: Icons.assignment_outlined,
                    label: 'Pengukuran Terakhir',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildTabButton(
                    index: 1,
                    icon: Icons.medical_services_outlined,
                    label: 'Imunisasi & vitamin',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Isi Konten sesuai Tab yang aktif
          if (selectedTabIndex == 0)
            _buildPengukuranPanel()
          else
            _buildImunisasiPanel(),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isActive = selectedTabIndex == index;
    return GestureDetector(
      onTap: () => onTabChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF9E334B) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? Colors.white : AnakkuColors.textDark,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : AnakkuColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPengukuranPanel() {
    final m = pengukuran;
    if (m == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Belum ada data pengukuran yang terverifikasi.',
            style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${m.tanggal} • ${m.usiaLabel}',
          style: const TextStyle(
            fontSize: 11.5,
            color: AnakkuColors.textMuted,
          ),
        ),
        const SizedBox(height: 10),

        // Pita Hijau Verifikasi Bidan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AnakkuColors.greenSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AnakkuColors.greenBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AnakkuColors.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  m.verifikasiLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.greenDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Grid 2x2: Baris 1 (Tinggi TB & Berat BB)
        Row(
          children: [
            Expanded(
              child: _MetricGridTile(
                title: 'Tinggi (TB)',
                value: m.tinggiBadan.toStringAsFixed(1),
                unit: 'cm',
                badgeText: m.tbBadgeLabel,
                tone: m.tone,
                icon: Icons.swap_vert_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricGridTile(
                title: 'Berat (BB)',
                value: m.beratBadan.toStringAsFixed(2),
                unit: 'kg',
                badgeText: m.bbBadge,
                tone: 'ok',
                icon: Icons.monitor_weight_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Grid 2x2: Baris 2 (LILA & Lingkar Kepala)
        Row(
          children: [
            Expanded(
              child: _MetricGridTile(
                title: 'LILA',
                value: m.lila.toStringAsFixed(1),
                unit: 'cm',
                badgeText: m.lilaBadge,
                tone: m.lilaTone,
                icon: Icons.open_in_full_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricGridTile(
                title: 'Lingkar Kepala',
                value: m.lingkarKepala.toStringAsFixed(1),
                unit: 'cm',
                badgeText: m.lkBadge,
                tone: 'ok',
                icon: Icons.sentiment_satisfied_alt_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImunisasiPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Catatan berkala imunisasi dan pemberian vitamin Balita',
          style: TextStyle(
            fontSize: 11.5,
            color: AnakkuColors.textMuted,
          ),
        ),
        const SizedBox(height: 12),
        if (imunisasiList.isEmpty)
          // Tampilan Empty State persis Gambar Figma 2
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 44),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AnakkuColors.divider),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 22,
                  color: Color(0xFF0D9488),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Belum ada riwayat imunisasi dan vitamin',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Catatan pemberian imunisasi dan vitamin anak akan tampil disini',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AnakkuColors.textHint,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: imunisasiList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final item = imunisasiList[i];
              final bool isImun = item.tipe.toLowerCase() == 'imunisasi';
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AnakkuColors.divider),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isImun
                            ? AnakkuColors.primarySoft
                            : AnakkuColors.greenSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isImun
                            ? Icons.vaccines_outlined
                            : Icons.medication_outlined,
                        color: isImun
                            ? AnakkuColors.primary
                            : AnakkuColors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AnakkuColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.tanggal} • ${item.usiaLabel} • ${item.petugas}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AnakkuColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AnakkuColors.greenSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.status,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AnakkuColors.greenDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _MetricGridTile extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final String badgeText;
  final String tone; // 'danger' | 'warning' | 'ok'
  final IconData icon;

  const _MetricGridTile({
    required this.title,
    required this.value,
    required this.unit,
    required this.badgeText,
    required this.tone,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDanger = tone == 'danger';
    final bool isWarning = tone == 'warning';

    final Color bgColor = isDanger
        ? const Color(0xFFFFF8F9)
        : (isWarning ? const Color(0xFFFFFDF5) : const Color(0xFFF6FEF9));
    final Color borderColor = isDanger
        ? const Color(0xFFFAC5D0)
        : (isWarning ? const Color(0xFFFDE68A) : const Color(0xFFBBF7D0));
    final Color badgeBg = isDanger
        ? const Color(0xFFE11D48)
        : (isWarning ? const Color(0xFFF59E0B) : const Color(0xFF0D9488));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AnakkuColors.textMuted,
                ),
              ),
              Icon(icon, size: 15, color: badgeBg),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AnakkuColors.textDark,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}




// [TEMPEL BLOK 3E DI SINI: KmsCounselingCard]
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AnakkuColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu Penyuluhan
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AnakkuColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 17,
                  color: AnakkuColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan Penyuluhan & Pendampingan',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Log konseling gizi dan kepatuhan PMT berkala',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Kotak Isi Catatan & Meta Konselor/Pendamping
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AnakkuColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catatan,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.55,
                    color: AnakkuColors.textDark,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: AnakkuColors.divider),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AnakkuColors.textMuted,
                              ),
                              children: [
                                const TextSpan(text: 'Konselor: '),
                                TextSpan(
                                  text: konselor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AnakkuColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AnakkuColors.textMuted,
                              ),
                              children: [
                                const TextSpan(text: 'Pendamping: '),
                                TextSpan(
                                  text: pendamping,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AnakkuColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Color(0xFF0D9488),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Kohort\nPosyandu',
                          style: TextStyle(
                            fontSize: 9.5,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D9488),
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