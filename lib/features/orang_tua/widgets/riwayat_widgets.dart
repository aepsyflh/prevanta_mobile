import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';
import '../models/riwayat_model.dart';
import 'anakku_widgets.dart';

// ---------------------------------------------------------------
// Warna status
// ---------------------------------------------------------------
class _Tone {
  final Color bg;
  final Color fg;
  const _Tone(this.bg, this.fg);

  static _Tone dari(String level) {
    switch (level) {
      case 'danger':
        return const _Tone(Color(0xFFFFE0E6), Color(0xFFDC2646));
      case 'warning':
        return const _Tone(Color(0xFFFFF0C2), Color(0xFFB45309));
      case 'info':
        return const _Tone(Color(0xFFDBEAFE), Color(0xFF1D4ED8));
      default:
        return const _Tone(Color(0xFFD7F2E0), AnakkuColors.greenDark);
    }
  }
}

// ---------------------------------------------------------------
// Status pendampingan
// ---------------------------------------------------------------
class StatusPendampingBar extends StatelessWidget {
  final String status;
  const StatusPendampingBar({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AnakkuColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AnakkuColors.primaryBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFE11D48),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Status Pendampingan:',
              style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AnakkuColors.primaryBorder),
            ),
            child: Text(
              status,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFFDC2646),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// Kartu pilih anak
// ---------------------------------------------------------------
class AnakSelectorCard extends StatelessWidget {
  final AnakRingkasModel anak;
  final List<AnakRingkasModel> daftarAnak;
  final ValueChanged<int> onGanti;

  const AnakSelectorCard({
    super.key,
    required this.anak,
    required this.daftarAnak,
    required this.onGanti,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Builder(
                builder: (context) {
                  final initial = getInitialsFromName(anak.nama);
                  final isLakiLaki = anak.isLakiLaki;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF9B2A4A),
                          shape: BoxShape.circle,
                          image: anak.fotoProfil != null && anak.fotoProfil!.isNotEmpty
                              ? DecorationImage(
                                  image: anak.fotoProfil!.startsWith('assets/')
                                      ? AssetImage(anak.fotoProfil!) as ImageProvider
                                      : ResizeImage(
                                          NetworkImage(anak.fotoProfil!),
                                          width: 150,
                                        ),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: (anak.fotoProfil == null || anak.fotoProfil!.isEmpty)
                            ? Center(
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    fontSize: initial.length > 1 ? 16 : 18,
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
                          width: 17,
                          height: 17,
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
                                fontSize: 8.5,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: anak.usiaLabel,
                            style: const TextStyle(
                              color: Color(0xFFDC2646),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(
                            text: '  •  ${anak.jenisKelaminLabel}',
                            style: const TextStyle(
                              color: AnakkuColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      anak.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NIK: ${anak.nik}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AnakkuColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<int>(
                onSelected: onGanti,
                itemBuilder: (_) => [
                  for (final a in daftarAnak)
                    PopupMenuItem<int>(value: a.id, child: Text(a.nama)),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EEEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ganti',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AnakkuColors.textDark,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AnakkuColors.divider),
          ),
          Row(
            children: [
              const Icon(Icons.history_toggle_off_rounded,
                  size: 15, color: AnakkuColors.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  anak.infoPosyandu,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AnakkuColors.textMuted,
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

// ---------------------------------------------------------------
// Tab Antropometri / Imunisasi
// ---------------------------------------------------------------
class RiwayatTabSwitcher extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const RiwayatTabSwitcher({
    super.key,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segmen(
              label: 'Antropometri',
              ikon: Icons.bar_chart_rounded,
              aktif: index == 0,
              onTap: () => onChanged(0),
            ),
          ),
          Expanded(
            child: _Segmen(
              label: 'Imunisasi & Vitamin',
              ikon: Icons.vaccines_outlined,
              aktif: index == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segmen extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  const _Segmen({
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? Colors.white : AppColors.slate500;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: aktif ? AppColors.primaryDarkDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: aktif
              ? [
                  BoxShadow(
                    color: AppColors.primaryDarkDeep.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, size: 16, color: warna),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(
                  fontSize: 12.5,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                  color: warna,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Antropometri: pemeriksaan terbaru (kompak & elegan)

class PemeriksaanTerbaruCard extends StatelessWidget {
  final PemeriksaanModel data;
  const PemeriksaanTerbaruCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnakkuColors.primaryBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AnakkuColors.primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE11D48),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.event_note_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            data.judul,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AnakkuColors.textDark,
                            ),
                          ),
                        ),
                        if (data.terbaru) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE0E6),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Terbaru',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFDC2646),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.tanggalLokasi,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Verifikasi Bar Kompak
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AnakkuColors.greenSoft,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AnakkuColors.greenBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: AnakkuColors.green,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AnakkuColors.textDark,
                      ),
                      children: [
                        const TextSpan(text: 'Verifikasi: '),
                        TextSpan(
                          text: data.verifikator,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AnakkuColors.greenDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4 Metrik Kompak (2 Baris x 2 Kolom)
          Row(
            children: [
              Expanded(
                child: _MetrikKompak(
                  label: 'TB',
                  ikon: Icons.straighten_rounded,
                  ikonWarna: AnakkuColors.textMuted,
                  metrik: data.tb,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetrikKompak(
                  label: 'BB',
                  ikon: Icons.balance_rounded,
                  ikonWarna: AnakkuColors.green,
                  metrik: data.bb,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MetrikKompak(
                  label: 'LiLA',
                  ikon: Icons.radio_button_unchecked_rounded,
                  ikonWarna: const Color(0xFFF59E0B),
                  metrik: data.lila,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetrikKompak(
                  label: 'LK',
                  ikon: Icons.psychology_alt_outlined,
                  ikonWarna: const Color(0xFFDB2777),
                  metrik: data.lk,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetrikKompak extends StatelessWidget {
  final String label;
  final IconData ikon;
  final Color ikonWarna;
  final MetrikModel metrik;

  const _MetrikKompak({
    required this.label,
    required this.ikon,
    required this.ikonWarna,
    required this.metrik,
  });

  @override
  Widget build(BuildContext context) {
    final tone = _Tone.dari(metrik.level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AnakkuColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 13, color: ikonWarna),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: tone.bg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  metrik.badge,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: tone.fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: metrik.nilaiTeks,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    TextSpan(
                      text: ' ${metrik.unit}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  metrik.footerNilai,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: tone.fg,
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

// Antropometri: pemeriksaan sebelumnya (dropdown expandable)

class PemeriksaanLamaCard extends StatefulWidget {
  final PemeriksaanModel data;
  final Color badgeColor;
  final bool initiallyExpanded;

  const PemeriksaanLamaCard({
    super.key,
    required this.data,
    this.badgeColor = const Color(0xFF334155),
    this.initiallyExpanded = false,
  });

  @override
  State<PemeriksaanLamaCard> createState() => _PemeriksaanLamaCardState();
}

class _PemeriksaanLamaCardState extends State<PemeriksaanLamaCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnakkuColors.divider, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Toggle dropdown
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.badgeColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${data.usiaBulan}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            height: 1.1,
                          ),
                        ),
                        const Text(
                          'Bln',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 8.5,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.judul,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AnakkuColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.tanggalLokasi,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AnakkuColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: _isExpanded
                            ? AnakkuColors.primarySoft
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: _isExpanded
                            ? AnakkuColors.primaryDark
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dropdown Body — conditional build agar subtree detail tidak di-build saat collapsed
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1, color: AnakkuColors.divider),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1EEEE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_outlined,
                                size: 13,
                                color: AnakkuColors.textMuted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Verifikasi: ${data.verifikator}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AnakkuColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _TileRingkas(label: 'TB', metrik: data.tb),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _TileRingkas(label: 'BB', metrik: data.bb),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _TileRingkas(
                                label: 'LiLA',
                                metrik: data.lila,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _TileRingkas(label: 'LK', metrik: data.lk),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _TileRingkas extends StatelessWidget {
  final String label;
  final MetrikModel metrik;

  const _TileRingkas({required this.label, required this.metrik});

  @override
  Widget build(BuildContext context) {
    final tone = _Tone.dari(metrik.level);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AnakkuColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${metrik.nilaiTeks} ${metrik.unit}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AnakkuColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metrik.ringkas,
            style: TextStyle(fontSize: 9.5, color: tone.fg),
          ),
        ],
      ),
    );
  }
}

// Imunisasi & Vitamin

class ImunisasiHeader extends StatelessWidget {
  final int jumlah;
  final VoidCallback? onBukuKia;

  const ImunisasiHeader({super.key, required this.jumlah, this.onBukuKia});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AnakkuColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AnakkuColors.primaryBorder),
              ),
              child: const Icon(Icons.shield_outlined,
                  color: AnakkuColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Imunisasi & Vitamin',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AnakkuColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AnakkuColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AnakkuColors.primaryBorder),
                    ),
                    child: Text(
                      '$jumlah Riwayat Tercatat',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AnakkuColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 40,
          child: OutlinedButton.icon(
            onPressed: onBukuKia,
            style: OutlinedButton.styleFrom(
              backgroundColor: AnakkuColors.primarySoft,
              side: const BorderSide(color: AnakkuColors.primaryBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined,
                size: 16, color: AnakkuColors.primaryDark),
            label: const Text(
              'Buku KIA Digital Posyandu',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AnakkuColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ImunisasiCard extends StatelessWidget {
  final ImunisasiModel data;
  const ImunisasiCard({super.key, required this.data});

  IconData get _ikon {
    switch (data.jenis) {
      case JenisImunisasi.vitamin:
        return Icons.science_outlined;
      case JenisImunisasi.obat:
        return Icons.assignment_outlined;
      case JenisImunisasi.vaksin:
        return Icons.vaccines_outlined;
      case JenisImunisasi.polio:
        return Icons.add_rounded;
      case JenisImunisasi.bcg:
        return Icons.bolt_outlined;
    }
  }

  bool get _hijau =>
      data.jenis == JenisImunisasi.vitamin || data.jenis == JenisImunisasi.obat;

  @override
  Widget build(BuildContext context) {
    final warnaIkon = _hijau ? AnakkuColors.green : AnakkuColors.primary;
    final bgIkon = _hijau ? AnakkuColors.greenSoft : AnakkuColors.primarySoft;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnakkuColors.divider),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgIkon,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_ikon, size: 20, color: warnaIkon),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nama,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.keterangan,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AnakkuColors.greenSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded,
                        size: 12, color: AnakkuColors.greenDark),
                    const SizedBox(width: 3),
                    Text(
                      data.status,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.greenDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AnakkuColors.divider),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _KolomInfo(
                  judul: 'TANGGAL / USIA',
                  nilai: data.tanggal,
                  sub: data.usiaLabel,
                ),
              ),
              Expanded(
                child: _KolomInfo(
                  judul: 'KADER / PETUGAS PJ',
                  nilai: data.petugas,
                  sub: data.jabatan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KolomInfo extends StatelessWidget {
  final String judul;
  final String nilai;
  final String sub;

  const _KolomInfo({
    required this.judul,
    required this.nilai,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: const TextStyle(
            fontSize: 9.5,
            letterSpacing: 0.3,
            color: AnakkuColors.textHint,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          nilai,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AnakkuColors.textDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: const TextStyle(
            fontSize: 11,
            color: AnakkuColors.textMuted,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------
// Info sinkronisasi & footer
// ---------------------------------------------------------------
class SyncInfoBox extends StatelessWidget {
  final String diperbarui;
  const SyncInfoBox({super.key, required this.diperbarui});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AnakkuColors.divider),
          ),
          child: const Row(
            children: [
              Icon(Icons.sync_rounded,
                  size: 16, color: AnakkuColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Seluruh data disinkronisasikan otomatis dengan Kartu Menuju Sehat (KMS) Posyandu.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Diperbarui: $diperbarui',
          style: const TextStyle(fontSize: 10, color: AnakkuColors.textHint),
        ),
      ],
    );
  }
}

class EnkripsiFooter extends StatelessWidget {
  const EnkripsiFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded,
            size: 13, color: AnakkuColors.textHint),
        SizedBox(width: 6),
        Flexible(
          child: Text(
            'Data terenkripsi dan diverifikasi oleh Puskesmas/Posyandu.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: AnakkuColors.textHint),
          ),
        ),
      ],
    );
  }
}

class RiwayatKosong extends StatelessWidget {
  final String pesan;
  const RiwayatKosong({super.key, required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnakkuColors.divider),
      ),
      child: Text(
        pesan,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
      ),
    );
  }
}