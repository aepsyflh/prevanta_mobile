import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';

import '../models/balita_verifikasi.dart';
import '../models/pemeriksaan_bidan.dart';
import 'verifikasi_widgets.dart';

/// Membuka popup "Pemeriksaan & Pengesahan Bidan".
/// Mengembalikan [PemeriksaanSheetResult] saat disahkan atau ditolak, null bila dibatalkan.
Future<PemeriksaanSheetResult?> showPemeriksaanSheet(
  BuildContext context,
  BalitaVerifikasi balita,
) {
  return showModalBottomSheet<PemeriksaanSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99000000),
    builder: (_) => PemeriksaanSheet(balita: balita),
  );
}

class PemeriksaanSheet extends StatefulWidget {
  final BalitaVerifikasi balita;

  const PemeriksaanSheet({super.key, required this.balita});

  @override
  State<PemeriksaanSheet> createState() => _PemeriksaanSheetState();
}

class _PemeriksaanSheetState extends State<PemeriksaanSheet> {
  late StatusGizi _status;
  late Set<String> _selected;
  final TextEditingController _catatan = TextEditingController();

  @override
  void initState() {
    super.initState();
    _status = widget.balita.status;
    _selected = tindakLanjutDefault(_status);
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  bool _isLocked(String id) =>
      id == kRujukanId && _status == StatusGizi.sangatPendek;

  void _pilihStatus(StatusGizi s) {
    setState(() {
      _status = s;
      _selected = tindakLanjutDefault(s);
    });
  }

  void _tambahTemplate(StatusGizi s) {
    final teks = templateCatatan(s);
    final lama = _catatan.text.trim();
    _catatan.text = lama.isEmpty ? teks : '$lama $teks';
    _catatan.selection = TextSelection.collapsed(offset: _catatan.text.length);
  }

  void _sahkan() {
    Navigator.of(context).pop(
      PemeriksaanSheetResult.sahkan(
        PemeriksaanBidan(
          status: _status,
          catatan: _catatan.text.trim(),
          tindakLanjut: Set<String>.of(_selected),
        ),
      ),
    );
  }

  Future<void> _konfirmasiTolak() async {
    final confirmed = await VerifikasiRejectConfirmDialog.show(
      context,
      namaBalita: widget.balita.nama,
      tanggalUkur: widget.balita.tanggalUkur,
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop(const PemeriksaanSheetResult.tolak());
    }
  }

  IconData _statusIcon(StatusGizi s) {
    switch (s) {
      case StatusGizi.normal:
        return Icons.check_rounded;
      case StatusGizi.pendek:
        return Icons.warning_amber_rounded;
      case StatusGizi.sangatPendek:
        return Icons.error_outline_rounded;
    }
  }

  // ====================== BUILD ======================
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 56,
              height: 5,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 18),
                    _buildInfoCard(),
                    const SizedBox(height: 16),
                    _buildMetricRow(),
                    const SizedBox(height: 22),
                    _buildKlasifikasi(),
                    const SizedBox(height: 22),
                    _buildCatatan(),
                    const SizedBox(height: 24),
                    _buildTindakLanjut(),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // ====================== HEADER ======================
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEEF0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VColors.pinkBorder),
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            color: VColors.primaryDark,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pemeriksaan & Pengesahan Bidan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VColors.textDark,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Verifikasi data penimbangan dan status gizi balita',
                style: TextStyle(fontSize: 12, color: VColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: const Key('btn_close_pemeriksaan_sheet'),
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 19,
                color: VColors.textBody,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ====================== INFO BALITA ======================
  Widget _buildInfoCard() {
    final b = widget.balita;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _infoRow('Nama Balita', b.nama),
          _infoRow('Usia Balita', '${b.umurBulan} Bln'),
          _infoRow('Nama Ibu', b.namaIbu),
          _infoRow('Nomor NIK', b.nik),
          _infoRow('Tanggal Ukur', b.tanggalUkur),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: VColors.textBody),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: VColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================== 4 KOTAK UKUR ======================
  Widget _buildMetricRow() {
    final b = widget.balita;
    final s = b.status;
    final abnormal = s != StatusGizi.normal;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _metricBox(
              label: 'PB / TB',
              value: b.pbTb.toStringAsFixed(1),
              unit: 'cm',
              bg: abnormal ? s.panelBg : null,
              border: abnormal ? s.softBorder : null,
              valueColor: abnormal ? s.deep : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _metricBox(
              label: 'BERAT\nBADAN',
              value: b.bb.toStringAsFixed(2),
              unit: 'kg',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _metricBox(
              label: 'LILA',
              value: b.lila.toStringAsFixed(1),
              unit: 'cm',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _metricBox(
              label: 'Z-SCORE',
              value: b.zScore.toStringAsFixed(2),
              unit: 'SD',
              bg: abnormal ? s.panelBg : null,
              border: abnormal ? s.softBorder : null,
              valueColor: abnormal ? s.deep : null,
              borderWidth: abnormal ? 1.4 : 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricBox({
    required String label,
    required String value,
    required String unit,
    Color? bg,
    Color? border,
    Color? valueColor,
    double borderWidth = 1,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: bg ?? const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: border ?? const Color(0xFFE2E8F0),
          width: borderWidth,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: VColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: valueColor ?? VColors.textDark,
                    ),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      fontSize: 11,
                      color: VColors.textBody,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================== KLASIFIKASI ======================
  Widget _buildKlasifikasi() {
    final sesuai = _status == widget.balita.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Klasifikasi Status Gizi (PB/U):',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: VColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              sesuai
                  ? 'Sesuai Z-Score (${widget.balita.zScoreLabel})'
                  : 'Dikoreksi bidan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: sesuai ? VColors.primary : const Color(0xFFB45309),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (int i = 0; i < StatusGizi.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _statusOption(StatusGizi.values[i])),
            ],
          ],
        ),
      ],
    );
  }

  Widget _statusOption(StatusGizi s) {
    final selected = _status == s;
    return InkWell(
      onTap: () => _pilihStatus(s),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? s.panelBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? s.color : VColors.border,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_statusIcon(s), size: 16, color: s.color),
              const SizedBox(width: 5),
              Text(
                s.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? s.deep : VColors.textBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ====================== CATATAN ======================
  Widget _buildCatatan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Catatan Hasil Pemeriksaan & Rekomendasi:',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: VColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Template:',
              style: TextStyle(fontSize: 11, color: VColors.textMuted),
            ),
            for (final s in StatusGizi.values) _templateChip(s),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _catatan,
          minLines: 3,
          maxLines: 5,
          style: const TextStyle(fontSize: 13, color: VColors.textDark),
          decoration: InputDecoration(
            hintText: 'Contoh: Berikan edukasi gizi seimbang, PMT pemulihan, evaluasi 2 minggu ke depan.',
            hintStyle: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: Color(0xFF9CA3AF),
            ),
            contentPadding: const EdgeInsets.all(14),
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
      ],
    );
  }

  Widget _templateChip(StatusGizi s) {
    return InkWell(
      onTap: () => _tambahTemplate(s),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: s.panelBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: s.softBorder),
        ),
        child: Text(
          '+ ${s.label}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: s.deep,
          ),
        ),
      ),
    );
  }

  // ====================== TINDAK LANJUT ======================
  Widget _buildTindakLanjut() {
    final items = tindakLanjutUntuk(_status);

    final String badge;
    final Color badgeFg;
    final Color badgeBg;
    switch (_status) {
      case StatusGizi.sangatPendek:
        badge = 'Protokol Wajib';
        badgeFg = const Color(0xFFBE123C);
        badgeBg = const Color(0xFFFFE4E6);
        break;
      case StatusGizi.pendek:
        badge = 'Disarankan';
        badgeFg = const Color(0xFFB45309);
        badgeBg = const Color(0xFFFEF3C7);
        break;
      case StatusGizi.normal:
        badge = 'Rutin';
        badgeFg = const Color(0xFF15803D);
        badgeBg = const Color(0xFFDCFCE7);
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.timelapse_rounded,
              size: 18,
              color: VColors.primary,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Tindak Lanjut Klinis Wajib & Intervensi:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: VColors.textDark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: badgeFg,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    badge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildPeringatan(),
        const SizedBox(height: 12),
        for (final item in items) _tindakItem(item),
      ],
    );
  }

  Widget _buildPeringatan() {
    final Color bg;
    final Color border;
    final Color titleColor;
    final Color bodyColor;
    final IconData icon;
    final List<TextSpan> spans;

    switch (_status) {
      case StatusGizi.sangatPendek:
        bg = const Color(0xFFFFF1F2);
        border = const Color(0xFFFECDD3);
        titleColor = const Color(0xFFBE123C);
        bodyColor = const Color(0xFF9F1239);
        icon = Icons.warning_amber_rounded;
        spans = const [
          TextSpan(
            text: 'Peringatan Klinis:',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: ' Status Sangat Pendek (< -3.0 SD) '),
          TextSpan(
            text: 'WAJIB',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: ' dirujuk ke Puskesmas Pembina untuk konfirmasi medis sesuai SOP Kemenkes RI.',
          ),
        ];
        break;
      case StatusGizi.pendek:
        bg = const Color(0xFFFFFBEB);
        border = const Color(0xFFFDE68A);
        titleColor = const Color(0xFFB45309);
        bodyColor = const Color(0xFF92400E);
        icon = Icons.info_outline_rounded;
        spans = const [
          TextSpan(
            text: 'Perhatian Klinis:',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: ' Status Pendek (-3.0 s/d < -2.0 SD) disarankan intervensi gizi dan pemantauan ketat. Rujukan atas pertimbangan bidan.',
          ),
        ];
        break;
      case StatusGizi.normal:
        bg = const Color(0xFFF0FDF4);
        border = const Color(0xFFBBF7D0);
        titleColor = const Color(0xFF15803D);
        bodyColor = const Color(0xFF166534);
        icon = Icons.check_circle_outline_rounded;
        spans = const [
          TextSpan(
            text: 'Status Normal:',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: ' tidak ada tindak lanjut wajib. Lanjutkan pemantauan pertumbuhan rutin setiap bulan.',
          ),
        ];
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: titleColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 12, height: 1.4, color: bodyColor),
                children: spans,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tindakItem(TindakLanjutItem item) {
    final locked = _isLocked(item.id);
    final checked = locked || _selected.contains(item.id);
    final judul = locked ? '${item.judul} (Wajib)' : item.judul;

    final Color boxColor = locked
        ? const Color(0xFF7B8794)
        : (checked ? VColors.action : Colors.white);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: locked
            ? null
            : () => setState(() {
                if (checked) {
                  _selected.remove(item.id);
                } else {
                  _selected.add(item.id);
                }
              }),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (checked && !locked)
                ? const Color(0xFFFFF8F8)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: (checked && !locked)
                  ? const Color(0xFFFECDD3)
                  : VColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: checked ? boxColor : const Color(0xFFCBD5E1),
                    width: 1.5,
                  ),
                ),
                child: checked
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (locked) ...[
                          const Icon(
                            Icons.lock_rounded,
                            size: 14,
                            color: Color(0xFF475569),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            judul,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: VColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (locked) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Terkunci Otomatis',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      item.deskripsi,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: VColors.textBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ====================== FOOTER (tombol) ======================
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('btn_tolak_pengukuran'),
                  onPressed: _konfirmasiTolak,
                  icon: const Icon(Icons.block_rounded, size: 17),
                  label: const Text(
                    'Tolak',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEE2E2),
                    foregroundColor: const Color(0xFFB91C1C),
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('btn_sahkan_data'),
                  onPressed: _sahkan,
                  icon: const Icon(Icons.verified_user_rounded, size: 18),
                  label: const Text(
                    'Sahkan Data',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VColors.action,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pop-up Dialog Konfirmasi Penolakan Pengukuran (mengadopsi gaya ProfilConfirmSaveDialog & Web).
class VerifikasiRejectConfirmDialog extends StatelessWidget {
  final String namaBalita;
  final String tanggalUkur;

  const VerifikasiRejectConfirmDialog({
    super.key,
    required this.namaBalita,
    required this.tanggalUkur,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String namaBalita,
    required String tanggalUkur,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => VerifikasiRejectConfirmDialog(
        namaBalita: namaBalita,
        tanggalUkur: tanggalUkur,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      elevation: 10,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon Atas 52x52
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFFFECACA),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.block_rounded,
                  size: 26,
                  color: Color(0xFFB91C1C),
                ),
              ),
              const SizedBox(height: 14),

              // Judul
              Text(
                'Tolak dan hapus pengukuran ini?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),

              // Deskripsi Dinamis
              Text.rich(
                TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textBody,
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(text: 'Pengukuran '),
                    TextSpan(
                      text: namaBalita,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    if (tanggalUkur.trim().isNotEmpty && tanggalUkur.trim() != '-') ...[
                      const TextSpan(text: ' pada '),
                      TextSpan(
                        text: tanggalUkur,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                    const TextSpan(
                      text:
                          ' akan dihapus. Kader akan menerima notifikasi dan dapat melakukan pengukuran ulang di bulan yang sama.',
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Tombol Aksi 1 Baris Sejajar
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        key: const Key('btn_batal_tolak_dialog'),
                        onPressed: () => Navigator.of(context).pop(false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFEAE3),
                          foregroundColor: AppColors.textDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        key: const Key('btn_konfirmasi_tolak_dialog'),
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9F1239),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Ya, Tolak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
