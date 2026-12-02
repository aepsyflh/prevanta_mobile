import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/shared/models/dashboard_model.dart';

// ══════════════════════════════════════════════════════════════════
//  AgeGroupStatusCard — Modern Clinical Typography
//  Plus Jakarta Sans (display/numbers) + Inter (body/labels)
//  Berry #BE3455 accent · Clean minimal card
// ══════════════════════════════════════════════════════════════════

class AgeGroupStatusCard extends StatelessWidget {
  final AgeGroupStat? stat023;
  final AgeGroupStat? stat2459;
  final int? totalDiukurHariIni;
  final int? totalBalita;

  const AgeGroupStatusCard({
    super.key,
    this.stat023,
    this.stat2459,
    this.totalDiukurHariIni,
    this.totalBalita,
  });

  @override
  Widget build(BuildContext context) {
    // ── Data Grup 1: 0–23 Bulan ──────────────────────────────────
    final int n023Total = stat023?.total ?? 24;
    final int n023Normal = stat023?.normal ?? 18;
    final int n023Pendek = stat023?.pendek ?? 4;
    final int n023Sangat = stat023?.sangat ?? 2;

    // ── Data Grup 2: 24–59 Bulan ─────────────────────────────────
    final int n2459Total = stat2459?.total ?? 18;
    final int n2459Normal = stat2459?.normal ?? 12;
    final int n2459Pendek = stat2459?.pendek ?? 3;
    final int n2459Sangat = stat2459?.sangat ?? 3;

    final int risikoGolden = n023Pendek + n023Sangat;

    final String subtitleDiukur = totalDiukurHariIni != null
        ? (totalBalita != null
            ? '$totalDiukurHariIni dari $totalBalita anak sudah diukur hari ini'
            : '$totalDiukurHariIni anak sudah diukur hari ini')
        : '42 dari 68 anak sudah diukur hari ini';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDEE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07BE3455),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Utama ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label kecil di atas judul
                      Text(
                        'STATUS BALITA',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: const Color(0xFFBE3455),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Per Kelompok Usia',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitleDiukur,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE8EDEE)),
                  ),
                  child: const Icon(
                    Icons.groups_2_outlined,
                    size: 20,
                    color: Color(0xFFBE3455),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFE8EDEE)),

          // ── Bagian 1: Usia 0–23 Bulan ─────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: _buildAgeCategoryBlock(
              title: 'Usia 0 – 23 Bulan',
              subtitle: '1000 Hari Pertama Kehidupan (Prioritas)',
              total: n023Total,
              normal: n023Normal,
              pendek: n023Pendek,
              sangat: n023Sangat,
              isPriority: true,
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFE8EDEE)),

          // ── Bagian 2: Usia 24–59 Bulan ────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: _buildAgeCategoryBlock(
              title: 'Usia 24 – 59 Bulan',
              subtitle: 'Balita Usia Prasekolah',
              total: n2459Total,
              normal: n2459Normal,
              pendek: n2459Pendek,
              sangat: n2459Sangat,
              isPriority: false,
            ),
          ),

          // ── Catatan Risiko Footer ───────────────────────────────
          if (risikoGolden > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFBEB),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
                border: Border(
                  top: BorderSide(color: Color(0xFFFDE68A)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Perhatian: Ada $risikoGolden balita usia 0–23 bulan berkategori pendek/sangat pendek yang perlu pendampingan gizi & PMT.',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF475569),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  // BLOK KATEGORI USIA
  // ════════════════════════════════════════════════════════════════
  Widget _buildAgeCategoryBlock({
    required String title,
    required String subtitle,
    required int total,
    required int normal,
    required int pendek,
    required int sangat,
    required bool isPriority,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      if (isPriority) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF2F4),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(0xFFF0C0CA),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            '1000 HPK',
                            style: GoogleFonts.inter(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFBE3455),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$total Balita',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 3 Kolom Status
        Row(
          children: [
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Normal',
                count: normal,
                indicatorColor: const Color(0xFF22C55E),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Pendek',
                count: pendek,
                indicatorColor: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCleanMetricItem(
                label: 'Sangat Pendek',
                count: sangat,
                indicatorColor: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════
  // ITEM METRIK STATUS
  // ════════════════════════════════════════════════════════════════
  Widget _buildCleanMetricItem({
    required String label,
    required int count,
    required Color indicatorColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Titik indikator + label
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Angka besar
          Text(
            '$count',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: const Color(0xFF1E293B),
              height: 1.0,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            'anak',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
