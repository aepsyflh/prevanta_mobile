import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/balita_verifikasi.dart';

// =============================================================
// verifikasi_widgets.dart
// Semua widget halaman Verifikasi Bidan dalam satu file:
//   1. VColors & StatusGiziStyle  -> warna, ikon, label
//   2. BidanHeader                -> logo, pill posyandu, notif, profil
//   3. VerifikasiDateRow          -> tanggal + "N Menunggu"
//   4. VerifikasiIntroCard        -> kartu "Verifikasi Data Balita"
//   5. VerifikasiFilterBar        -> search + dropdown gender + reset
//   6. StatusFilterChips          -> chip status
//   7. BalitaVerifikasiCard       -> kartu balita (bisa dropdown)
//   8. PaginationBar              -> info & tombol halaman
//   9. VerifikasiFooterPanel      -> mode kader, keluar, copyright
//  10. PrevantaBottomNav          -> bottom nav (item aktif kotak pink)
// =============================================================


/// Warna dasar (sama dengan palet dashboard kader).
class VColors {
  static const primary = Color(0xFF9E1C3F);
  static const primaryDark = Color(0xFF7A122E);
  static const action = Color(0xFFB3294E); // tombol utama
  static const pageBg = Color(0xFFFFF8F6);
  static const border = Color(0xFFE5E7EB);
  static const textDark = Color(0xFF111827);
  static const textBody = Color(0xFF4B5563);
  static const textMuted = Color(0xFF6B7280);
  static const success = Color(0xFF15803D);
  static const pinkSoft = Color(0xFFFFEDEE);
  static const pinkBorder = Color(0xFFFFD6DB);
}

/// Warna & ikon per status gizi.
extension StatusGiziStyle on StatusGizi {
  String get label => switch (this) {
        StatusGizi.normal => 'Normal',
        StatusGizi.pendek => 'Pendek',
        StatusGizi.sangatPendek => 'Sangat Pendek',
      };

  String get tinggiLabel =>
      this == StatusGizi.normal ? 'Tinggi Normal' : 'Tinggi Rendah';

  Color get color => switch (this) {
        StatusGizi.normal => const Color(0xFF16A34A),
        StatusGizi.pendek => const Color(0xFFD97706),
        StatusGizi.sangatPendek => const Color(0xFFBE123C),
      };

  Color get softBg => switch (this) {
        StatusGizi.normal => const Color(0xFFDCFCE7),
        StatusGizi.pendek => const Color(0xFFFEF3C7),
        StatusGizi.sangatPendek => const Color(0xFFFFE4E6),
      };

  Color get softBorder => switch (this) {
        StatusGizi.normal => const Color(0xFFBBF7D0),
        StatusGizi.pendek => const Color(0xFFFDE68A),
        StatusGizi.sangatPendek => const Color(0xFFFECDD3),
      };

  Color get deep => switch (this) {
        StatusGizi.normal => const Color(0xFF15803D),
        StatusGizi.pendek => const Color(0xFFB45309),
        StatusGizi.sangatPendek => const Color(0xFF9F1239),
      };

  Color get panelBg => switch (this) {
        StatusGizi.normal => const Color(0xFFF0FDF4),
        StatusGizi.pendek => const Color(0xFFFFFBEB),
        StatusGizi.sangatPendek => const Color(0xFFFFE9EB),
      };

  IconData get icon => switch (this) {
        StatusGizi.normal => Icons.check_circle_outline_rounded,
        StatusGizi.pendek => Icons.info_outline_rounded,
        StatusGizi.sangatPendek => Icons.warning_amber_rounded,
      };
}


/// Header atas: logo, pill posyandu, notifikasi & profil.
/// Isinya sama dengan _buildTopHeader di dashboard_kader.dart,
/// jadi nanti dashboard juga bisa memakai widget ini.
class BidanHeader extends StatelessWidget {
  final String posyanduLabel;
  final int notifCount;
  final double horizontalPadding;
  final VoidCallback? onNotifTap;
  final VoidCallback? onProfileTap;

  const BidanHeader({
    super.key,
    required this.posyanduLabel,
    this.notifCount = 0,
    this.horizontalPadding = 16,
    this.onNotifTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/logo_prevanta.png',
                height: 60,
                fit: BoxFit.contain,
                semanticLabel: 'Prevanta',
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: VColors.primaryDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  posyanduLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: onNotifTap,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF4A4A4A),
                      size: 26,
                    ),
                    visualDensity: VisualDensity.compact,
                    splashRadius: 22,
                  ),
                  if (notifCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFBE123C),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$notifCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: VColors.primaryDark,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


/// Baris tanggal (kiri) dan jumlah data menunggu verifikasi (kanan).
class VerifikasiDateRow extends StatelessWidget {
  final String tanggal;
  final int menunggu;
  final double horizontalPadding;

  const VerifikasiDateRow({
    super.key,
    required this.tanggal,
    required this.menunggu,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 15, color: VColors.textBody),
              const SizedBox(width: 6),
              Text(
                tanggal,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: VColors.textBody,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5677F),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$menunggu Menunggu',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VColors.textBody,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


/// Kartu putih "Verifikasi Data Balita" dengan garis merah di kiri judul.
class VerifikasiIntroCard extends StatelessWidget {
  final double horizontalPadding;

  const VerifikasiIntroCard({super.key, this.horizontalPadding = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E8E8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 26,
                decoration: BoxDecoration(
                  color: VColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Verifikasi Data Balita',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: VColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: VColors.textBody,
              ),
              children: [
                TextSpan(text: 'Cukup klik tombol '),
                TextSpan(
                  text: '"Periksa & Sahkan"',
                  style: TextStyle(color: VColors.primary),
                ),
                TextSpan(
                  text:
                      ' untuk meninjau rekaman penimbangan dan memvalidasi gizi balita.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// Kolom pencarian + dropdown gender + tombol Reset.
class VerifikasiFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final JenisKelamin? gender;
  final ValueChanged<JenisKelamin?> onGenderChanged;
  final VoidCallback onReset;
  final double horizontalPadding;

  const VerifikasiFilterBar({
    super.key,
    required this.searchController,
    required this.onQueryChanged,
    required this.gender,
    required this.onGenderChanged,
    required this.onReset,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari nama balita, NIK, nama ibu...',
              hintStyle:
                  const TextStyle(fontSize: 13, color: VColors.textMuted),
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: VColors.textMuted),
              filled: true,
              fillColor: const Color(0xFFF4F1F0),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: VColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: VColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: VColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<JenisKelamin?>(
                      value: gender,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: VColors.textBody),
                      style: const TextStyle(
                        fontSize: 13,
                        color: VColors.textDark,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: null,
                          child: Text('Semua Gender (L/P)'),
                        ),
                        DropdownMenuItem(
                          value: JenisKelamin.lakiLaki,
                          child: Text('Laki-laki (L)'),
                        ),
                        DropdownMenuItem(
                          value: JenisKelamin.perempuan,
                          child: Text('Perempuan (P)'),
                        ),
                      ],
                      onChanged: onGenderChanged,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded,
                    size: 15, color: VColors.textBody),
                label: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: VColors.textBody,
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


/// Chip filter status yang bisa di-scroll horizontal.
class StatusFilterChips extends StatelessWidget {
  final StatusGizi? selected; // null = Semua Status
  final int total;
  final Map<StatusGizi, int> counts;
  final ValueChanged<StatusGizi?> onChanged;
  final double horizontalPadding;

  const StatusFilterChips({
    super.key,
    required this.selected,
    required this.total,
    required this.counts,
    required this.onChanged,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        children: [
          _chip(
            label: 'Semua Status ($total)',
            isSelected: selected == null,
            bg: const Color(0xFFEFF1F5),
            border: const Color(0xFFE2E8F0),
            fg: VColors.textDark,
            onTap: () => onChanged(null),
          ),
          for (final s in StatusGizi.values)
            _chip(
              label: '${s.label} (${counts[s] ?? 0})',
              isSelected: selected == s,
              bg: s == StatusGizi.normal ? const Color(0xFFEFF1F5) : s.softBg,
              border: s == StatusGizi.normal
                  ? const Color(0xFFE2E8F0)
                  : s.softBorder,
              fg: s == StatusGizi.normal ? VColors.textDark : s.deep,
              onTap: () => onChanged(s),
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required Color bg,
    required Color border,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? VColors.action : bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? VColors.action : border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : fg,
            ),
          ),
        ),
      ),
    );
  }
}


/// Kartu balita yang bisa dibuka (dropdown) untuk melihat detail pengukuran.
class BalitaVerifikasiCard extends StatelessWidget {
  final BalitaVerifikasi balita;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onPeriksa;

  const BalitaVerifikasiCard({
    super.key,
    required this.balita,
    required this.isExpanded,
    required this.onToggle,
    required this.onPeriksa,
  });

  @override
  Widget build(BuildContext context) {
    final b = balita;
    final barColor = b.sudahSah ? VColors.success : b.status.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Column(
              children: [
                _buildHeader(),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: isExpanded
                      ? _buildDetail()
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
          // Garis warna di sisi kiri kartu
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: barColor),
          ),
        ],
      ),
    );
  }

  // ---------- BAGIAN HEADER (selalu tampil) ----------
  Widget _buildHeader() {
    final b = balita;
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: VColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildTag(),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Ibu: ${b.namaIbu}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: VColors.textBody,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        child: Icon(Icons.circle,
                            size: 4, color: Color(0xFF9CA3AF)),
                      ),
                      Flexible(
                        child: Text(
                          b.nik,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: VColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildZScorePill(),
            const SizedBox(width: 2),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 220),
              child: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: VColors.primary, size: 22),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final b = balita;
    final isL = b.jenisKelamin == JenisKelamin.lakiLaki;
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFBE4E8),
              border: Border.all(color: const Color(0xFFF3C6CF), width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: b.fotoAsset != null
                ? Image.asset(
                    b.fotoAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _avatarFallback(),
                  )
                : _avatarFallback(),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                isL ? 'L' : 'P',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback() =>
      const Icon(Icons.child_care_rounded, color: VColors.primary, size: 26);

  // Pill umur, atau pill "Sah" kalau sudah disahkan
  Widget _buildTag() {
    final b = balita;
    if (b.sudahSah) {
      return _pill(
        bg: const Color(0xFFDCFCE7),
        border: const Color(0xFFBBF7D0),
        fg: VColors.success,
        icon: Icons.verified_outlined,
        text: 'Sah',
      );
    }
    return _pill(
      bg: b.status.softBg,
      border: b.status.softBorder,
      fg: b.status.deep,
      text: '${b.umurBulan} Bln',
    );
  }

  Widget _pill({
    required Color bg,
    required Color border,
    required Color fg,
    required String text,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZScorePill() {
    final s = balita.status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: s.softBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: s.softBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: 13, color: s.color),
          const SizedBox(width: 4),
          Text(
            balita.zScoreLabel,
            style: TextStyle(
              fontSize: 10.5,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w800,
              color: s.deep,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- BAGIAN DETAIL (muncul saat dropdown dibuka) ----------
  Widget _buildDetail() {
    final b = balita;
    final s = b.status;
    final highlight = s == StatusGizi.normal ? VColors.textDark : s.color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: s.panelBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: s.softBorder),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 13, color: VColors.textBody),
                        const SizedBox(width: 6),
                        Text(
                          b.tanggalUkur,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: s.softBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: s.softBorder),
                      ),
                      child: Text(
                        s.tinggiLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: s.deep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _MeasureBox(
                        label: 'PB / TB',
                        value: b.pbTb.toStringAsFixed(1),
                        unit: 'cm',
                        valueColor: highlight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MeasureBox(
                        label: 'BB',
                        value: b.bb.toStringAsFixed(2),
                        unit: 'kg',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MeasureBox(
                        label: 'LiLA',
                        value: b.lila.toStringAsFixed(1),
                        unit: 'cm',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: s.softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(s.icon, size: 15, color: s.deep),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${s.label} (${b.zScoreLabel})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: s.deep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onPeriksa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VColors.action,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            b.sudahSah ? 'Lihat Detail' : 'Periksa &\nSahkan',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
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

class _MeasureBox extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color valueColor;

  const _MeasureBox({
    required this.label,
    required this.value,
    required this.unit,
    this.valueColor = VColors.textDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1E4E6)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: VColors.textBody),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: valueColor,
              height: 1.2,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(fontSize: 10.5, color: VColors.textMuted),
          ),
        ],
      ),
    );
  }
}


/// Info "Menampilkan x - y dari z" + tombol halaman.
class PaginationBar extends StatelessWidget {
  final int currentPage; // mulai dari 1
  final int totalPages;
  final int totalItems;
  final int perPage;
  final ValueChanged<int> onPageChanged;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.perPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final start = totalItems == 0 ? 0 : (currentPage - 1) * perPage + 1;
    final end = math.min(currentPage * perPage, totalItems);

    // Tampilkan maksimal 5 nomor halaman
    final int first =
        math.max(1, math.min(currentPage - 2, math.max(1, totalPages - 4)));
    final last = math.min(totalPages, first + 4);

    return Column(
      children: [
        Text(
          'Menampilkan $start - $end dari $totalItems balita terdata',
          style: const TextStyle(fontSize: 12.5, color: VColors.textDark),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _navButton('‹ Sebelumnya', currentPage > 1,
                () => onPageChanged(currentPage - 1)),
            const SizedBox(width: 8),
            for (int p = first; p <= last; p++) ...[
              _pageButton(p),
              const SizedBox(width: 8),
            ],
            _navButton('Berikutnya ›', currentPage < totalPages,
                () => onPageChanged(currentPage + 1)),
          ],
        ),
      ],
    );
  }

  Widget _navButton(String text, bool enabled, VoidCallback onTap) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFFDF1F1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled ? VColors.pinkBorder : const Color(0xFFF3E6E6),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: enabled ? FontWeight.w700 : FontWeight.w500,
            color: enabled ? VColors.primary : const Color(0xFFA8A0A0),
          ),
        ),
      ),
    );
  }

  Widget _pageButton(int page) {
    final isActive = page == currentPage;
    return InkWell(
      onTap: () => onPageChanged(page),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? VColors.action : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive ? VColors.action : VColors.pinkBorder,
          ),
        ),
        child: Text(
          '$page',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : VColors.textDark,
          ),
        ),
      ),
    );
  }
}


/// Panel pink di bawah: Mode Mobile / Kader, Keluar Akun, dan copyright.
class VerifikasiFooterPanel extends StatelessWidget {
  final VoidCallback? onModeKader;
  final VoidCallback? onKeluar;
  final String versiText;
  final double horizontalPadding;

  const VerifikasiFooterPanel({
    super.key,
    this.onModeKader,
    this.onKeluar,
    this.versiText = 'Versi Sistem Kader 2.4 • Desa Sukamaju',
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VColors.pinkSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE1E4)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onModeKader,
              icon: const Icon(Icons.swap_horiz_rounded, size: 20),
              label: const Text(
                'Mode Mobile / Kader',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD3E2CB),
                foregroundColor: const Color(0xFF1F4D2B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onKeluar,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text(
                'Keluar Akun',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFC2456A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '© 2025 Prevanta — Sistem Integrasi Pencatatan Stunting\nPosyandu Generasi Emas Indonesia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: VColors.textBody,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            versiText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFFC2456A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

/// Bottom navigation custom (item aktif punya kotak pink).
/// Bisa dipakai ulang di dashboard_bidan, monitoring, dll.
class PrevantaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const PrevantaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItem> _items = [
    _NavItem(Icons.home_rounded, 'Dashboard'),
    _NavItem(Icons.sentiment_satisfied_alt_rounded, 'Monitoring'),
    _NavItem(Icons.straighten_rounded, 'Verifikasi'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(child: _buildItem(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final item = _items[index];
    final selected = index == currentIndex;
    final color = selected ? VColors.primaryDark : const Color(0xFF94A3B8);

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 34,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFDE4E9) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 22, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}