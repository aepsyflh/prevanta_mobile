import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';

// ─────────────────────────────────────────────
// MODEL DATA BALITA MONITORING
// ─────────────────────────────────────────────
class BalitaMonitoringItem {
  final String id;
  final String nama;
  final String nik;
  final String usia;
  final String tanggalLahir;
  final String ibu;
  final String tanggalUkur;
  final double pbTb;
  final double bb;
  final double lila;
  final String statusKey; // 'danger' | 'warning' | 'info' | 'normal'
  final String highlightLabel; // 'Sesuai KMS' | 'Perlu Pemantauan' | 'Perlu Rujukan'
  final String? statusPertumbuhan; // 'normal' | 'pendek' | 'sangat pendek'
  final String? zScore;
  final String? referralLabel;
  final String initial;
  final Color avatarColor;
  final Color? avatarBgColor;
  final Color? avatarTextColor;
  final String jenisKelamin; // 'L' atau 'P'
  final String? photoUrl;

  const BalitaMonitoringItem({
    required this.id,
    required this.nama,
    required this.nik,
    required this.usia,
    required this.tanggalLahir,
    required this.ibu,
    required this.tanggalUkur,
    required this.pbTb,
    required this.bb,
    required this.lila,
    required this.statusKey,
    required this.highlightLabel,
    this.statusPertumbuhan,
    this.zScore,
    this.referralLabel,
    required this.initial,
    required this.avatarColor,
    this.avatarBgColor,
    this.avatarTextColor,
    this.jenisKelamin = 'L',
    this.photoUrl,
  });
}

// ─────────────────────────────────────────────
// SHARED BALITA MONITORING CARD (DROPDOWN EXPANDABLE)
// ─────────────────────────────────────────────
class BalitaMonitoringCard extends StatefulWidget {
  final BalitaMonitoringItem item;

  /// true = mode Kader (tampilkan icon edit). false = mode Bidan (view only).
  final bool showActions;

  final VoidCallback? onLihatKms;
  final VoidCallback? onEdit;
  final bool initiallyExpanded;

  const BalitaMonitoringCard({
    super.key,
    required this.item,
    this.showActions = false,
    this.onLihatKms,
    this.onEdit,
    this.initiallyExpanded = false,
  });

  @override
  State<BalitaMonitoringCard> createState() => _BalitaMonitoringCardState();
}

class _BalitaMonitoringCardState extends State<BalitaMonitoringCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  ({Color accent, Color bg, Color border, Color text, IconData icon}) get _statusStyle {
    switch (widget.item.statusKey) {
      case 'danger':
        return (
          accent: const Color(0xFFDC2626),
          bg: const Color(0xFFFFF1F2),
          border: const Color(0xFFFECDD3),
          text: const Color(0xFFDC2626),
          icon: Icons.warning_rounded,
        );
      case 'warning':
        return (
          accent: const Color(0xFFD97706),
          bg: const Color(0xFFFFFBEB),
          border: const Color(0xFFFDE68A),
          text: const Color(0xFFD97706),
          icon: Icons.warning_rounded,
        );
      case 'info':
        return (
          accent: const Color(0xFF2563EB),
          bg: const Color(0xFFEFF6FF),
          border: const Color(0xFFBFDBFE),
          text: const Color(0xFF1D4ED8),
          icon: Icons.info_rounded,
        );
      case 'normal':
        return (
          accent: const Color(0xFF16A34A),
          bg: const Color(0xFFF0FDF4),
          border: const Color(0xFFBBF7D0),
          text: const Color(0xFF15803D),
          icon: Icons.check_circle_rounded,
        );
      default:
        return (
          accent: const Color(0xFF94A3B8),
          bg: const Color(0xFFF8FAFC),
          border: const Color(0xFFE2E8F0),
          text: const Color(0xFF64748B),
          icon: Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final st = _statusStyle;
    final isLakiLaki = item.jenisKelamin.toUpperCase() == 'L';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Garis vertikal indikator status di sisi kiri
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4.5,
            child: Container(
              color: st.accent,
            ),
          ),

          // Konten Card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER ROW (Bagian Atas Divider): Bisa diklik untuk toggle dropdown
                InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar dengan badge gender di pojok kanan bawah
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Avatar balita (foto asli jika diunggah, atau inisial brand Prevanta #B02A5A + putih seperti web)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryDark,
                              ),
                              child: ClipOval(
                                child: (item.photoUrl != null &&
                                        item.photoUrl!.isNotEmpty &&
                                        !item.photoUrl!.contains('ui-avatars.com'))
                                    ? (item.photoUrl!.startsWith('assets/')
                                        ? Image.asset(
                                            item.photoUrl!,
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.network(
                                            item.photoUrl!,
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover,
                                            filterQuality: FilterQuality.medium,
                                            errorBuilder: (context, error, stackTrace) =>
                                                Center(
                                              child: Text(
                                                item.initial,
                                                style: AppTextStyles.h3.copyWith(
                                                  fontSize: 17,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ))
                                    : Center(
                                        child: Text(
                                          item.initial,
                                          style: AppTextStyles.h3.copyWith(
                                            fontSize: 17,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                              ),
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
                                    style: GoogleFonts.plusJakartaSans(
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
                      ),
                      const SizedBox(width: 12),

                      // Identitas balita: Nama, NIK, Usia & Tanggal Lahir
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                                letterSpacing: -0.2,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NIK: ${item.nik}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                // Usia Pill Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF1F2),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFFECDD3), width: 0.8),
                                  ),
                                  child: Text(
                                    item.usia,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFBE3455),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '•',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: const Color(0xFFCBD5E1),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Lahir: ${item.tanggalLahir}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF64748B),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Tanggal Ukur & Tombol Chevron Dropdown
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            item.tanggalUkur,
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedRotation(
                            turns: _isExpanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _isExpanded
                                    ? AppColors.primaryLight
                                    : const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: _isExpanded
                                    ? AppColors.primaryDark
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. KONTEN DETAIL BAWAH DIVIDER (DROPDOWN EXPAND/COLLAPSE)
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // DIVIDER LINE
                      const SizedBox(height: 14),
                      const _DividerLine(color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),

                      // METRIC ANTROPOMETRI (3 BOXES: PB/TB, BB, LILA)
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              label: 'PB / TB',
                              value: '${item.pbTb}',
                              unit: 'cm',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              label: 'BB',
                              value: '${item.bb}',
                              unit: 'kg',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              label: 'LILA',
                              value: '${item.lila}',
                              unit: 'cm',
                            ),
                          ),
                        ],
                      ),

                      // STATUS & RUJUKAN BADGES (Sesuai Web Prevanta)
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // 1. Badge Highlight (Sesuai KMS / Perlu Pemantauan / Perlu Rujukan)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: st.bg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: st.border, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  st.icon,
                                  size: 13,
                                  color: st.text,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  item.highlightLabel,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: st.text,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 2. Badge Status Pertumbuhan Medis (Normal / Pendek / Sangat Pendek) & Z-Score sesuai CSS Web
                          if (item.statusPertumbuhan != null && item.statusPertumbuhan!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: st.bg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: st.border, width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.statusPertumbuhan!.toUpperCase(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: st.text,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  if (item.zScore != null && item.zScore!.isNotEmpty) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${item.zScore} SD)',
                                      style: GoogleFonts.inter(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: st.text.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),

                      // DIVIDER SEBELUM ACTION ROW
                      const SizedBox(height: 14),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFF1F5F9),
                      ),
                      const SizedBox(height: 12),

                      // ACTION ROW (Lihat KMS + Icon Edit)
                      Row(
                        children: [
                          // Tombol Lihat KMS
                          Material(
                            color: const Color(0xFFBE3455),
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: widget.onLihatKms,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.show_chart_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Lihat KMS',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const Spacer(),

                          // Tombol Edit (Kader Mode)
                          if (widget.showActions)
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                onTap: widget.onEdit,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.edit_note_rounded,
                                      size: 18,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  crossFadeState: _isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HELPER WIDGETS
// ─────────────────────────────────────────────

/// Garis pembatas lurus menggunakan LayoutBuilder (aman dari constraint infinity)
class _DividerLine extends StatelessWidget {
  final Color color;

  const _DividerLine({
    this.color = const Color(0xFFE2E8F0),
  });

  @override
  Widget build(BuildContext context) {
    const double height = 1.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Container(
          width: width.isFinite && width > 0 ? width : double.infinity,
          height: height,
          color: color,
        );
      },
    );
  }
}

/// Kotak Antropometri (PB/TB, BB, LILA)
class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
