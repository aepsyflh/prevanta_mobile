import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Card Hero Capaian Layanan Posyandu
/// Menggabungkan Capaian Penimbangan (Hadir vs Target) dan Prevalensi Stunting
class PosyanduCoverageHeroCard extends StatelessWidget {
  final int totalBalita;
  final int hadirDitimbang;
  final double prevalensi;
  final int stuntingCount;

  const PosyanduCoverageHeroCard({
    super.key,
    required this.totalBalita,
    required this.hadirDitimbang,
    required this.prevalensi,
    required this.stuntingCount,
  });

  @override
  Widget build(BuildContext context) {
    final sisaBelumHadir = math.max(0, totalBalita - hadirDitimbang);
    final double rasioHadir = totalBalita > 0 ? (hadirDitimbang / totalBalita) : 0.0;
    final double persenHadir = rasioHadir * 100;

    final isAboveTarget = prevalensi > 14.0; // Target nasional stunting Kemenkes < 14%

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDEE)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_rounded,
                      size: 16,
                      color: Color(0xFFBE3455),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Capaian Layanan Posyandu',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  'Bulan Ini',
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2 Kolom: Kiri (Capaian Penimbangan) | Kanan (Prevalensi Stunting)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kolom Kiri: Penimbangan
                Expanded(
                  flex: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hadir Ditimbang',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 3),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$hadirDitimbang',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1E293B),
                                letterSpacing: -0.6,
                                height: 1.1,
                              ),
                            ),
                            TextSpan(
                              text: ' / $totalBalita Balita',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: rasioHadir.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFBE3455)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '${persenHadir.toStringAsFixed(1).replaceAll('.', ',')}% Selesai',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '• Sisa $sisaBelumHadir',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF64748B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Divider Vertikal Pemisah Kolom
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: const Color(0xFFF1F5F9),
                ),

                // Kolom Kanan: Prevalensi Stunting
                Expanded(
                  flex: 9,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prevalensi Stunting',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${prevalensi.toStringAsFixed(1).replaceAll('.', ',')}%',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: isAboveTarget ? const Color(0xFFBE3455) : const Color(0xFF16A34A),
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$stuntingCount Balita Terindikasi',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: isAboveTarget ? const Color(0xFFFFF1F2) : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isAboveTarget ? const Color(0xFFFECDD3) : const Color(0xFFBBF7D0),
                          ),
                        ),
                        child: Text(
                          isAboveTarget ? 'Di Atas Target (<14%)' : 'Sesuai Target (<14%)',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isAboveTarget ? const Color(0xFFE11D48) : const Color(0xFF16A34A),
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
}

/// Panel Triase Epidemiologi Status Gizi Balita (WHO)
/// 3 Kolom Seimbang: Normal (Hijau), Pendek (Kuning), Sangat Pendek (Merah)
class EpidemiologyTriagePanel extends StatelessWidget {
  final int giziNormal;
  final int pendek;
  final int sangatPendek;
  final int totalTertimbang;

  const EpidemiologyTriagePanel({
    super.key,
    required this.giziNormal,
    required this.pendek,
    required this.sangatPendek,
    required this.totalTertimbang,
  });

  @override
  Widget build(BuildContext context) {
    final total = totalTertimbang > 0 ? totalTertimbang : (giziNormal + pendek + sangatPendek);
    final double pctNormal = total > 0 ? (giziNormal / total * 100) : 0.0;
    final double pctPendek = total > 0 ? (pendek / total * 100) : 0.0;
    final double pctSangat = total > 0 ? (sangatPendek / total * 100) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDEE)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE3455).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_rounded,
                    size: 18,
                    color: Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Distribusi Status Gizi (WHO)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Text(
                '$total Balita Diukur',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Horizontal Proportional Distribution Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: total == 0
                  ? Container(color: const Color(0xFFE2E8F0))
                  : Row(
                      children: [
                        if (giziNormal > 0)
                          Expanded(
                            flex: math.max(1, (pctNormal * 10).toInt()),
                            child: Container(color: const Color(0xFF16A34A)),
                          ),
                        if (pendek > 0)
                          Expanded(
                            flex: math.max(1, (pctPendek * 10).toInt()),
                            child: Container(color: const Color(0xFFD97706)),
                          ),
                        if (sangatPendek > 0)
                          Expanded(
                            flex: math.max(1, (pctSangat * 10).toInt()),
                            child: Container(color: const Color(0xFFDC2626)),
                          ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 14),

          // 3 Kolom Triase Seimbang
          Row(
            children: [
              // 1. Gizi Normal
              Expanded(
                child: _TriageColumnItem(
                  tag: 'Normal',
                  tagColor: const Color(0xFF15803D),
                  tagBgColor: const Color(0xFFF0FDF4),
                  count: giziNormal,
                  percentage: pctNormal,
                  statusNote: 'Jalur Hijau KMS',
                  statusColor: const Color(0xFF16A34A),
                ),
              ),

              Container(width: 1, height: 64, color: const Color(0xFFF1F5F9)),

              // 2. Kondisi Pendek
              Expanded(
                child: _TriageColumnItem(
                  tag: 'Pendek',
                  tagColor: const Color(0xFFB45309),
                  tagBgColor: const Color(0xFFFFFBEB),
                  count: pendek,
                  percentage: pctPendek,
                  statusNote: 'Perlu Pantau',
                  statusColor: const Color(0xFFD97706),
                ),
              ),

              Container(width: 1, height: 64, color: const Color(0xFFF1F5F9)),

              // 3. Sangat Pendek (Stunting)
              Expanded(
                child: _TriageColumnItem(
                  tag: 'Sgt Pendek',
                  tagColor: const Color(0xFFB91C1C),
                  tagBgColor: const Color(0xFFFFF1F2),
                  count: sangatPendek,
                  percentage: pctSangat,
                  statusNote: 'Perlu Rujukan',
                  statusColor: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TriageColumnItem extends StatelessWidget {
  final String tag;
  final Color tagColor;
  final Color tagBgColor;
  final int count;
  final double percentage;
  final String statusNote;
  final Color statusColor;

  const _TriageColumnItem({
    required this.tag,
    required this.tagColor,
    required this.tagBgColor,
    required this.count,
    required this.percentage,
    required this.statusNote,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: tagBgColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tag,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: tagColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$count',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                    letterSpacing: -0.5,
                    height: 1.0,
                  ),
                ),
                TextSpan(
                  text: ' Anak',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${percentage.toStringAsFixed(1).replaceAll('.', ',')}%',
            style: GoogleFonts.inter(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            statusNote,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}
