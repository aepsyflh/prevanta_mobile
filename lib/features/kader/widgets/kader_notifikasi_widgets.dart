import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/features/kader/models/kader_rejection_notification.dart';
import 'package:prevanta_mobile/features/kader/service/kader_notifikasi_service.dart';

/// Kartu item notifikasi penolakan pengukuran dari Bidan (selaras 1:1 dengan versi Web).
class KaderRejectionNotifCard extends StatelessWidget {
  final KaderRejectionNotification notification;
  final bool highlightUnread;
  final VoidCallback onDeleteTap;

  const KaderRejectionNotifCard({
    super.key,
    required this.notification,
    required this.highlightUnread,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = highlightUnread ? const Color(0xFFFFF1F2) : Colors.white;
    final borderColor =
        highlightUnread ? const Color(0xFFFECDD3) : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ikon kiri penolakan
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4E6),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.block_rounded,
              size: 18,
              color: Color(0xFFBE123C),
            ),
          ),
          const SizedBox(width: 12),

          // Konten utama kartu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris atas: Label "DITOLAK BIDAN" + unread dot + tombol hapus satuan
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'DITOLAK BIDAN',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.35,
                              color: const Color(0xFFBE123C),
                            ),
                          ),
                          if (highlightUnread) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE11D48),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        key: Key('btn_delete_notif_${notification.id}'),
                        onTap: onDeleteTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),

                // Nama Balita
                Text(
                  notification.namaBalita,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),

                // NIK Balita
                Text.rich(
                  TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.slate600,
                    ),
                    children: [
                      const TextSpan(text: 'NIK: '),
                      TextSpan(
                        text: notification.nikBalita,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Baris bawah: Tanggal Pengukuran & Waktu Penolakan
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: AppColors.slate500,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        notification.tanggalPengukuran,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slate500,
                        ),
                      ),
                    ),
                    if (notification.createdAt.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        notification.createdAt,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.slate500,
                        ),
                      ),
                    ],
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

/// Pop-up Konfirmasi Hapus Notifikasi Penolakan (Model ProfilConfirmSaveDialog).
/// Mendukung mode hapus satuan maupun hapus semua dengan state loading & error inline.
class KaderNotifDeleteConfirmDialog extends StatefulWidget {
  final bool isDeleteAll;
  final String? namaBalita;
  final int totalCount;
  final Future<KaderNotifikasiActionResult> Function() onConfirm;

  const KaderNotifDeleteConfirmDialog({
    super.key,
    required this.isDeleteAll,
    this.namaBalita,
    this.totalCount = 0,
    required this.onConfirm,
  });

  static Future<KaderNotifikasiActionResult?> showSingle(
    BuildContext context, {
    required String namaBalita,
    required Future<KaderNotifikasiActionResult> Function() onConfirm,
  }) {
    return showDialog<KaderNotifikasiActionResult>(
      context: context,
      barrierDismissible: true,
      builder: (_) => KaderNotifDeleteConfirmDialog(
        isDeleteAll: false,
        namaBalita: namaBalita,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<KaderNotifikasiActionResult?> showDeleteAll(
    BuildContext context, {
    required int totalCount,
    required Future<KaderNotifikasiActionResult> Function() onConfirm,
  }) {
    return showDialog<KaderNotifikasiActionResult>(
      context: context,
      barrierDismissible: true,
      builder: (_) => KaderNotifDeleteConfirmDialog(
        isDeleteAll: true,
        totalCount: totalCount,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<KaderNotifDeleteConfirmDialog> createState() =>
      _KaderNotifDeleteConfirmDialogState();
}

class _KaderNotifDeleteConfirmDialogState
    extends State<KaderNotifDeleteConfirmDialog> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _handleConfirm() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await widget.onConfirm();
    if (!mounted) return;

    if (result.success || result.statusCode == 404) {
      Navigator.of(context).pop(result);
      return;
    }

    setState(() {
      _isSubmitting = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isDeleteAll
        ? 'Hapus Semua Notifikasi?'
        : 'Hapus Notifikasi Penolakan?';
    final confirmLabel = widget.isDeleteAll ? 'Ya, Hapus Semua' : 'Ya, Hapus';

    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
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
                // Ikon Atas 48x48 (identik ProfilConfirmSaveDialog)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primaryTint,
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 26,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 14),

                // Judul
                Text(
                  title,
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
                    children: widget.isDeleteAll
                        ? [
                            const TextSpan(
                              text: 'Apakah Anda yakin ingin menghapus seluruh ',
                            ),
                            TextSpan(
                              text: '${widget.totalCount} notifikasi penolakan',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  '? Semua notifikasi yang dihapus tidak dapat dikembalikan.',
                            ),
                          ]
                        : [
                            const TextSpan(
                              text:
                                  'Apakah Anda yakin ingin menghapus notifikasi penolakan untuk ',
                            ),
                            TextSpan(
                              text: widget.namaBalita ?? 'balita ini',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  '? Notifikasi yang dihapus tidak dapat dikembalikan.',
                            ),
                          ],
                  ),
                  textAlign: TextAlign.center,
                ),

                // Pesan error inline jika request gagal
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFBE123C),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Tombol Aksi 1 Baris Sejajar
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          key: const Key('btn_batal_hapus_notif_dialog'),
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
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
                          key: const Key('btn_konfirmasi_hapus_notif_dialog'),
                          onPressed: _isSubmitting ? null : _handleConfirm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                AppColors.primaryDark.withValues(alpha: 0.65),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  confirmLabel,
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
      ),
    );
  }
}

/// Empty state ketika belum ada notifikasi penolakan dari Bidan.
class KaderNotifEmptyState extends StatelessWidget {
  const KaderNotifEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                size: 28,
                color: AppColors.slate400,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Tidak ada notifikasi',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.slate700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Penolakan pengukuran dari bidan akan muncul di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: AppColors.slate500,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state ketika pemuatan daftar notifikasi gagal.
class KaderNotifErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const KaderNotifErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF1F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 26,
                color: Color(0xFFBE123C),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Gagal Memuat Notifikasi',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: AppColors.slate500,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
