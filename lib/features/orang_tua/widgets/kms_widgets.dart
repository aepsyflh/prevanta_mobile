// File: lib/features/orang_tua/widgets/kms_widgets.dart
import 'package:flutter/material.dart';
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
                    Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: data.jenisKelamin == 'L'
                                ? AnakkuColors.avatarLaki
                                : AnakkuColors.avatarPerempuan,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.child_care_rounded,
                            size: 34,
                            color: data.jenisKelamin == 'L'
                                ? AnakkuColors.amber
                                : AnakkuColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D9488),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            data.jenisKelamin == 'L' ? '♂ L' : '♀ P',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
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




// [TEMPEL BLOK 3D DI SINI: KmsGrowthChartCard & _KmsWhoChartPainter]
class KmsGrowthChartCard extends StatelessWidget {
  final String namaPanggilan;
  final String activeChartKey; // 'tb-u' | 'bb-u' | 'bb-tb'
  final ValueChanged<String> onChartTabChanged;
  final Map<String, List<KmsChartPointModel>> charts;

  const KmsGrowthChartCard({
    super.key,
    required this.namaPanggilan,
    required this.activeChartKey,
    required this.onChartTabChanged,
    required this.charts,
  });

  @override
  Widget build(BuildContext context) {
    final List<KmsChartPointModel> currentPoints =
        charts[activeChartKey] ?? const [];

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
          // Judul Grafik
          const Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 18,
                color: AnakkuColors.primary,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Grafik Pertumbuhan (KMS Digital)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(
            'Standar Baku Antropometri WHO & Kemenkes RI',
            style: TextStyle(
              fontSize: 11,
              color: AnakkuColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          // 3 Tab Indikator: TB/U | BB/U | BB/TB
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3F4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'tb-u',
                    title: 'TB/U',
                    subtitle: '(Tinggi/U)',
                  ),
                ),
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'bb-u',
                    title: 'BB/U',
                    subtitle: '(Berat/U)',
                  ),
                ),
                Expanded(
                  child: _buildChartTab(
                    chartKey: 'bb-tb',
                    title: 'BB/TB',
                    subtitle: '(Gizi)',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kotak Kanvas Grafik WHO
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AnakkuColors.divider),
            ),
            child: currentPoints.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada data titik pengukuran untuk grafik ini.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  )
                : CustomPaint(
                    painter: _KmsWhoChartPainter(
                      points: currentPoints,
                      showWhoZones: activeChartKey == 'tb-u',
                    ),
                  ),
          ),
          const SizedBox(height: 14),

          // Legenda 2x2 sesuai Figma
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  isLinePill: true,
                  color: const Color(0xFF881337),
                  label: 'Pertumbuhan $namaPanggilan',
                  isBold: true,
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFD1FAE5),
                  borderColor: const Color(0xFF34D399),
                  label: 'Normal (-2 sd +2 SD)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFFEF3C7),
                  borderColor: const Color(0xFFFBBF24),
                  label: 'Pendek (-3 sd -2 SD)',
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFFFE4E6),
                  borderColor: const Color(0xFFF87171),
                  label: 'Sangat Pendek (< -3 SD)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartTab({
    required String chartKey,
    required String title,
    required String subtitle,
  }) {
    final bool isActive = activeChartKey == chartKey;
    return GestureDetector(
      onTap: () => onChartTabChanged(chartKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFB83B5E) : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isActive ? Colors.white : AnakkuColors.textDark,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 9.5,
                color: isActive ? Colors.white70 : AnakkuColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    Color? borderColor,
    required String label,
    bool isLinePill = false,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Container(
          width: isLinePill ? 14 : 11,
          height: isLinePill ? 6 : 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(isLinePill ? 4 : 3),
            border: borderColor != null ? Border.all(color: borderColor) : null,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              color: isBold ? AnakkuColors.textDark : AnakkuColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _KmsWhoChartPainter extends CustomPainter {
  final List<KmsChartPointModel> points;
  final bool showWhoZones;

  const _KmsWhoChartPainter({
    required this.points,
    required this.showWhoZones,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double leftPad = 42.0;
    const double rightPad = 14.0;
    const double topPad = 14.0;
    const double bottomPad = 28.0;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;

    // Batas sumbu Y: untuk TB/U gunakan rentang Z-Score WHO (-4 s/d +3 SD) seperti di BalitaKmsController.php
    double minY = -4.0;
    double maxY = 3.0;

    if (!showWhoZones) {
      final ys = points.map((p) => p.y);
      final minVal = ys.reduce((a, b) => a < b ? a : b);
      final maxVal = ys.reduce((a, b) => a > b ? a : b);
      minY = (minVal - 2.0).floorToDouble();
      maxY = (maxVal + 2.0).ceilToDouble();
      if (maxY == minY) maxY = minY + 5.0;
    }

    double valueToY(double val) {
      final clamped = val.clamp(minY, maxY);
      final ratio = (clamped - minY) / (maxY - minY);
      return topPad + (1.0 - ratio) * chartH;
    }

    // 1. Gambar Zona Warna WHO jika tab TB/U aktif
    if (showWhoZones) {
      final double yPlus2 = valueToY(2.0);
      final double yMinus2 = valueToY(-2.0);
      final double yMinus3 = valueToY(-3.0);
      final double yMinus4 = valueToY(-4.0);

      // Zona Hijau Normal (+2 SD s/d -2 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yPlus2, leftPad + chartW, yMinus2),
        Paint()..color = const Color(0xFFD1FAE5).withOpacity(0.55),
      );
      // Zona Kuning Pendek (-2 SD s/d -3 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus2, leftPad + chartW, yMinus3),
        Paint()..color = const Color(0xFFFEF3C7).withOpacity(0.70),
      );
      // Zona Merah Sangat Pendek (-3 SD s/d -4 SD)
      canvas.drawRect(
        Rect.fromLTRB(leftPad, yMinus3, leftPad + chartW, yMinus4),
        Paint()..color = const Color(0xFFFFE4E6).withOpacity(0.75),
      );

      // Garis threshold (+2 SD, 0 Med, -2 SD, -3 SD)
      final thresholds = <Map<String, dynamic>>[
        {'val': 2.0, 'label': '+2 SD', 'color': const Color(0xFF059669), 'solid': false},
        {'val': 0.0, 'label': '0 (Med)', 'color': const Color(0xFF10B981), 'solid': true},
        {'val': -2.0, 'label': '-2 SD', 'color': const Color(0xFFD97706), 'solid': false},
        {'val': -3.0, 'label': '-3 SD', 'color': const Color(0xFFE11D48), 'solid': false},
      ];

      for (final t in thresholds) {
        final double y = valueToY(t['val'] as double);
        final Color c = t['color'] as Color;
        final bool solid = t['solid'] as bool;
        final Paint linePaint = Paint()
          ..color = c.withOpacity(solid ? 0.85 : 0.65)
          ..strokeWidth = solid ? 1.5 : 1.0;

        if (solid) {
          canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartW, y), linePaint);
        } else {
          double startX = leftPad;
          while (startX < leftPad + chartW) {
            canvas.drawLine(
              Offset(startX, y),
              Offset((startX + 4).clamp(leftPad, leftPad + chartW), y),
              linePaint,
            );
            startX += 7;
          }
        }

        final tp = TextPainter(
          text: TextSpan(
            text: t['label'] as String,
            style: TextStyle(
              color: c,
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(2, y - tp.height / 2));
      }
    } else {
      // Grid sumbu Y standar untuk BB/U dan BB/TB
      for (int i = 0; i <= 3; i++) {
        final double val = minY + ((maxY - minY) / 3) * i;
        final double y = valueToY(val);
        canvas.drawLine(
          Offset(leftPad, y),
          Offset(leftPad + chartW, y),
          Paint()..color = AnakkuColors.divider,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: val.toStringAsFixed(0),
            style: const TextStyle(
              color: AnakkuColors.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
      }
    }

    // 2. Hitung posisi koordinat tiap titik pemeriksaan
    final List<Offset> offsets = [];
    final int n = points.length;
    for (int i = 0; i < n; i++) {
      final double x = n > 1
          ? leftPad + (i / (n - 1)) * chartW
          : leftPad + chartW / 2;
      final double y = valueToY(points[i].y);
      offsets.add(Offset(x, y));

      // Garis grid vertikal tipis & label sumbu X
      canvas.drawLine(
        Offset(x, topPad),
        Offset(x, topPad + chartH),
        Paint()
          ..color = Colors.black.withOpacity(0.05)
          ..strokeWidth = 1,
      );

      final bool isLast = i == n - 1;
      final xTp = TextPainter(
        text: TextSpan(
          text: points[i].labelX,
          style: TextStyle(
            color: isLast ? const Color(0xFFE11D48) : AnakkuColors.textMuted,
            fontSize: 8.5,
            fontWeight: isLast ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xTp.paint(
        canvas,
        Offset(x - xTp.width / 2, topPad + chartH + 8),
      );
    }

    // 3. Gambar Garis Kurva Pertumbuhan Anak
    if (offsets.length > 1) {
      final Path path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF881337)
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 4. Gambar Bulatan Titik & Kotak Callout pada Titik Terakhir
    for (int i = 0; i < offsets.length; i++) {
      final Offset pt = offsets[i];
      final bool isLast = i == offsets.length - 1;

      canvas.drawCircle(
        pt,
        isLast ? 4.8 : 3.8,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        pt,
        isLast ? 3.6 : 2.6,
        Paint()
          ..color = isLast
              ? const Color(0xFFE11D48)
              : const Color(0xFF881337),
      );

      if (isLast && points[i].calloutTitle.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${points[i].calloutTitle}\n',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: points[i].calloutSub,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
        )..layout();

        final double boxW = tp.width + 14;
        final double boxH = tp.height + 8;
        final double boxLeft =
            (pt.dx - boxW - 8).clamp(leftPad + 2, leftPad + chartW - boxW);
        final double boxTop =
            (pt.dy - boxH / 2).clamp(topPad + 2, topPad + chartH - boxH - 2);

        final RRect rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(boxLeft, boxTop, boxW, boxH),
          const Radius.circular(6),
        );
        canvas.drawRRect(
          rrect,
          Paint()..color = const Color(0xFF6B1D36),
        );
        tp.paint(canvas, Offset(boxLeft + 7, boxTop + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KmsWhoChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.showWhoZones != showWhoZones;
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