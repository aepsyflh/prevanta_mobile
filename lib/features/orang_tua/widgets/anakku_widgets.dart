import 'package:flutter/material.dart';

import '../models/anakku_model.dart';

class AnakkuColors {
  AnakkuColors._();

  static const background = Color(0xFFFAF7F2);
  static const primary = Color(0xFFD95D76);
  static const primaryDark = Color(0xFFA63A55);
  static const primarySoft = Color(0xFFFFF1F3);
  static const primaryBorder = Color(0xFFF6C9D2);

  static const textDark = Color(0xFF1E1B1C);
  static const textMuted = Color(0xFF7C7678);
  static const textHint = Color(0xFFB0AAAC);
  static const divider = Color(0xFFEDE7E8);

  static const green = Color(0xFF2E9E5B);
  static const greenDark = Color(0xFF1E7F45);
  static const greenSoft = Color(0xFFEFFAF3);
  static const greenBorder = Color(0xFFC6EBD4);

  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFFFBEA);
  static const amberBorder = Color(0xFFF6E3A1);

  static const avatarLaki = Color(0xFFFFF4C2);
  static const avatarPerempuan = Color(0xFFFFE3E8);
}

/// Warna berdasarkan level dari API: 'danger' | 'warning' | 'ok'.
class LevelStyle {
  final Color aksen;
  final Color soft;
  final Color border;
  final Color chipBg;
  final Color chipText;

  const LevelStyle({
    required this.aksen,
    required this.soft,
    required this.border,
    required this.chipBg,
    required this.chipText,
  });

  static LevelStyle dari(String level) {
    switch (level) {
      case 'danger':
        return const LevelStyle(
          aksen: AnakkuColors.primary,
          soft: AnakkuColors.primarySoft,
          border: AnakkuColors.primaryBorder,
          chipBg: Color(0xFFFFE0E6),
          chipText: AnakkuColors.primaryDark,
        );
      case 'warning':
        return const LevelStyle(
          aksen: Color(0xFFF59E0B),
          soft: AnakkuColors.amberSoft,
          border: AnakkuColors.amberBorder,
          chipBg: Color(0xFFFFF0C2),
          chipText: AnakkuColors.amber,
        );
      default:
        return const LevelStyle(
          aksen: AnakkuColors.green,
          soft: AnakkuColors.greenSoft,
          border: AnakkuColors.greenBorder,
          chipBg: Color(0xFFD7F2E0),
          chipText: AnakkuColors.greenDark,
        );
    }
  }
}

class PrevantaAppBar extends StatelessWidget {
  final String namaPosyandu;
  final int jumlahNotifikasi;
  final VoidCallback? onNotifikasiTap;
  final VoidCallback? onProfilTap;

  const PrevantaAppBar({
    super.key,
    required this.namaPosyandu,
    this.jumlahNotifikasi = 0,
    this.onNotifikasiTap,
    this.onProfilTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo_prevanta.png',
                  height: 40,
                  errorBuilder: (_, __, ___) => const Row(
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        color: AnakkuColors.primary,
                        size: 26,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Prevanta',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AnakkuColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AnakkuColors.primaryDark,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    namaPosyandu,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onNotifikasiTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 4),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 26,
                    color: AnakkuColors.textDark,
                  ),
                ),
                if (jumlahNotifikasi > 0)
                  Positioned(
                    right: -4,
                    top: -2,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AnakkuColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$jumlahNotifikasi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: onProfilTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AnakkuColors.primaryDark,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WelcomeBanner extends StatelessWidget {
  final String tanggal;
  final String sapaan;

  const WelcomeBanner({
    super.key,
    required this.tanggal,
    this.sapaan = 'Bunda & Ayah!',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFC08B98), Color(0xFFF6E4E8), Color(0xFFFFFFFF)],
        ),
        boxShadow: [
          BoxShadow(
            color: AnakkuColors.primaryDark.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 40, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selamat Datang,',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AnakkuColors.textDark,
              ),
            ),
            Text(
              sapaan,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AnakkuColors.primaryDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pantau nutrisi, grafik, KMS WHO balita tercinta, serta jadwal posyandu dan imunisasi terjadwal langsung dari genggaman anda',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AnakkuColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 14,
                  color: AnakkuColors.textDark,
                ),
                const SizedBox(width: 6),
                Text(
                  tanggal,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AnakkuColors.textDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final String badge;
  final bool denganGarisAksen;
  final Color badgeBackground;
  final Color badgeColor;

  const SectionHeader({
    super.key,
    required this.judul,
    required this.badge,
    this.subjudul,
    this.denganGarisAksen = false,
    this.badgeBackground = const Color(0xFFEFEAEA),
    this.badgeColor = AnakkuColors.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (denganGarisAksen) ...[
              Container(
                width: 6,
                height: 20,
                decoration: BoxDecoration(
                  color: AnakkuColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AnakkuColors.textDark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: badgeColor,
                ),
              ),
            ),
          ],
        ),
        if (subjudul != null) ...[
          const SizedBox(height: 6),
          Text(
            subjudul!,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: AnakkuColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class AgendaCard extends StatelessWidget {
  final AgendaPosyanduModel agenda;
  final double width;

  const AgendaCard({super.key, required this.agenda, required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AnakkuColors.primaryBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AnakkuColors.primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AnakkuColors.primarySoft,
                  border: Border.all(color: AnakkuColors.primaryBorder),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.prioritasLabel,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  agenda.hariLagiLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AnakkuColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            agenda.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AnakkuColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            agenda.deskripsi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: AnakkuColors.textMuted,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AnakkuColors.divider),
          ),
          Row(
            children: [
              Container(
                width: 48,
                height: 52,
                decoration: BoxDecoration(
                  color: AnakkuColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      agenda.bulanSingkat,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      agenda.tanggalHari,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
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
                      agenda.waktuLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AnakkuColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      agenda.lokasi,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AnakkuColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kotak hasil pengukuran terakhir (PB/TB, BB, LILA).
class PengukuranBox extends StatelessWidget {
  final BalitaAnakkuModel anak;

  const PengukuranBox({super.key, required this.anak});

  @override
  Widget build(BuildContext context) {
    final style = LevelStyle.dari(anak.level);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: style.soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: style.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 14,
                    color: style.aksen,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    anak.tanggalUkur,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AnakkuColors.textMuted,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: style.chipBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    anak.statusPertumbuhan,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: style.chipText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TileUkur(
                  label: 'PB / TB',
                  nilai: anak.pbTb.toString(),
                  satuan: 'cm',
                  borderColor: style.border,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TileUkur(
                  label: 'BB',
                  nilai: anak.bb.toString(),
                  satuan: 'kg',
                  borderColor: style.border,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TileUkur(
                  label: 'LILA',
                  nilai: anak.lila.toString(),
                  satuan: 'cm',
                  borderColor: style.border,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            anak.zScoreFootnote,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: style.chipText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TileUkur extends StatelessWidget {
  final String label;
  final String nilai;
  final String satuan;
  final Color borderColor;

  const _TileUkur({
    required this.label,
    required this.nilai,
    required this.satuan,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AnakkuColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: nilai,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.textDark,
                  ),
                ),
                TextSpan(
                  text: ' $satuan',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AnakkuColors.textMuted,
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

class PeringatanChip extends StatelessWidget {
  final String teks;
  final String? keterangan;
  final bool bahaya;

  const PeringatanChip({
    super.key,
    required this.teks,
    this.keterangan,
    this.bahaya = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaTeks = bahaya ? AnakkuColors.primaryDark : AnakkuColors.amber;
    final bg = bahaya ? AnakkuColors.primarySoft : AnakkuColors.amberSoft;
    final border = bahaya
        ? AnakkuColors.primaryBorder
        : AnakkuColors.amberBorder;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            bahaya
                ? Icons.warning_amber_rounded
                : Icons.local_hospital_outlined,
            size: 16,
            color: warnaTeks,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: teks,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: warnaTeks,
                    ),
                  ),
                  if (keterangan != null && keterangan!.isNotEmpty)
                    TextSpan(
                      text: '  •  $keterangan',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AnakkuColors.textHint,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class AnakCard extends StatelessWidget {
  final BalitaAnakkuModel anak;
  final VoidCallback? onTap;
  final VoidCallback? onLihatKms;

  const AnakCard({super.key, required this.anak, this.onTap, this.onLihatKms});

  bool get _normal => anak.level == 'ok';

  @override
  Widget build(BuildContext context) {
    final warnaAksen = LevelStyle.dari(anak.level).aksen;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 7, color: warnaAksen),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfil(),
                    const SizedBox(height: 12),
                    _buildInfoIbu(),
                    const SizedBox(height: 12),
                    PengukuranBox(anak: anak),
                    if (!_normal) ...[
                      const SizedBox(height: 8),
                      PeringatanChip(
                        teks: anak.statusPertumbuhan,
                        keterangan: anak.zScoreTerakhirNote,
                        bahaya: anak.level == 'danger',
                      ),
                    ],
                    if (anak.tindakLanjutLabel != null &&
                        anak.tindakLanjutLabel!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      PeringatanChip(
                        teks: anak.tindakLanjutLabel!,
                        keterangan: anak.catatanPenyuluhan,
                      ),
                    ],
                    const SizedBox(height: 12),
                    _buildTombolKms(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfil() {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 62,
                decoration: BoxDecoration(
                  color: anak.jenisKelamin == 'L'
                      ? AnakkuColors.avatarLaki
                      : AnakkuColors.avatarPerempuan,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AnakkuColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    anak.jenisKelamin,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anak.nama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AnakkuColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NIK: ${anak.nik}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AnakkuColors.textHint,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1EEEE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        anak.usiaLabel,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AnakkuColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '•  Lahir: ${anak.tanggalLahir}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AnakkuColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AnakkuColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoIbu() {
    final alamat = anak.alamat;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AnakkuColors.divider),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_outline_rounded,
            size: 16,
            color: AnakkuColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              alamat != null && alamat.isNotEmpty
                  ? '${anak.namaOrangTua}\n$alamat'
                  : anak.namaOrangTua,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AnakkuColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTombolKms() {
    final isi = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.bar_chart_rounded,
          size: 18,
          color: _normal ? AnakkuColors.primary : Colors.white,
        ),
        const SizedBox(width: 8),
        Text(
          'Lihat Buku KMS & Grafik WHO',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: _normal ? AnakkuColors.primary : Colors.white,
          ),
        ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: _normal
          ? OutlinedButton(
              onPressed: onLihatKms,
              style: OutlinedButton.styleFrom(
                shape: shape,
                side: const BorderSide(color: AnakkuColors.primaryBorder),
                backgroundColor: Colors.white,
              ),
              child: isi,
            )
          : ElevatedButton(
              onPressed: onLihatKms,
              style: ElevatedButton.styleFrom(
                shape: shape,
                elevation: 0,
                backgroundColor: AnakkuColors.primary,
              ),
              child: isi,
            ),
    );
  }
}
