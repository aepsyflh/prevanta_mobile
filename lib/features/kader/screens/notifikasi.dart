import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/models/kader_rejection_notification.dart';
import 'package:prevanta_mobile/features/kader/service/kader_notifikasi_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_notifikasi_widgets.dart';

class KaderNotifikasiScreen extends StatefulWidget {
  const KaderNotifikasiScreen({super.key});

  @override
  State<KaderNotifikasiScreen> createState() => _KaderNotifikasiScreenState();
}

class _KaderNotifikasiScreenState extends State<KaderNotifikasiScreen> {
  final KaderNotifikasiService _service = KaderNotifikasiService();

  bool _isInitialLoading = true;
  String? _errorMessage;
  Set<String> _sessionUnreadIds = {};

  @override
  void initState() {
    super.initState();
    _loadNotifications(markReadOnLoad: true);
  }

  Future<void> _loadNotifications({bool markReadOnLoad = false}) async {
    if (!mounted) return;
    setState(() {
      _errorMessage = null;
    });

    final result = await _service.fetchNotifications(force: true);
    if (!mounted) return;

    if (result.success) {
      final unreadIds = result.notifications
          .where((n) => n.isUnread)
          .map((n) => n.id)
          .toSet();

      setState(() {
        _isInitialLoading = false;
        _errorMessage = null;
        if (markReadOnLoad || unreadIds.isNotEmpty) {
          _sessionUnreadIds = unreadIds;
        }
      });

      if (markReadOnLoad && result.unreadCount > 0) {
        unawaited(_service.markAllAsRead());
      }
    } else {
      setState(() {
        _isInitialLoading = false;
        _errorMessage =
            result.message ?? 'Gagal memuat daftar notifikasi penolakan.';
      });
    }
  }

  Future<void> _onDeleteSingle(KaderRejectionNotification item) async {
    final result = await KaderNotifDeleteConfirmDialog.showSingle(
      context,
      namaBalita: item.namaBalita,
      onConfirm: () => _service.deleteNotification(item.id),
    );

    if (!mounted || result == null) return;

    setState(() {
      _sessionUnreadIds.remove(item.id);
    });

    if (result.statusCode == 404) {
      await _loadNotifications();
      if (!mounted) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor:
            result.success ? AppColors.primaryDark : AppColors.slate600,
      ),
    );
  }

  Future<void> _onDeleteAll(int totalCount) async {
    final result = await KaderNotifDeleteConfirmDialog.showDeleteAll(
      context,
      totalCount: totalCount,
      onConfirm: () => _service.deleteAllNotifications(),
    );

    if (!mounted || result == null) return;

    setState(() {
      _sessionUnreadIds.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.judulhalaman,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifikasi Penolakan',
          style: AppTextStyles.pageTitle.copyWith(fontSize: 17),
        ),
        actions: [
          IconButton(
            key: const Key('btn_refresh_kader_notif'),
            onPressed: () => _loadNotifications(markReadOnLoad: true),
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.primaryDarkDeep,
            ),
            tooltip: 'Perbarui',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          const MockupBackground(),
          ValueListenableBuilder<List<KaderRejectionNotification>>(
            valueListenable: _service.notificationsNotifier,
            builder: (context, items, _) {
              final hasItems = items.isNotEmpty;
              final activeUnreadVisualCount = items
                  .where((item) =>
                      item.isUnread || _sessionUnreadIds.contains(item.id))
                  .length;

              return Column(
                children: [
                  // Subjudul singkat
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Daftar pengukuran balita yang ditolak bidan. Silakan lakukan pengukuran ulang pada balita terkait.',
                        style: AppTextStyles.pageSubtitle.copyWith(height: 1.4),
                      ),
                    ),
                  ),

                  // Bar Ringkasan & Tombol Hapus Semua (tampil bila ada notifikasi)
                  if (!_isInitialLoading && hasItems)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '${items.length} notifikasi',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slate700,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: activeUnreadVisualCount > 0
                                          ? const Color(0xFFFFE4E6)
                                          : const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      activeUnreadVisualCount > 0
                                          ? '$activeUnreadVisualCount Baru'
                                          : 'Terbaca',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: activeUnreadVisualCount > 0
                                            ? const Color(0xFFBE123C)
                                            : AppColors.slate500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: const Color(0xFFFFF1F2),
                              borderRadius: BorderRadius.circular(9),
                              child: InkWell(
                                key: const Key('btn_hapus_semua_notif'),
                                onTap: () => _onDeleteAll(items.length),
                                borderRadius: BorderRadius.circular(9),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: const Color(0xFFFECDD3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 14,
                                        color: Color(0xFFBE123C),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Hapus Semua',
                                        style: GoogleFonts.inter(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFBE123C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Daftar Notifikasi / Loading / Error / Empty
                  Expanded(
                    child: _isInitialLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryDarkDeep,
                            ),
                          )
                        : _errorMessage != null && !hasItems
                            ? KaderNotifErrorState(
                                message: _errorMessage!,
                                onRetry: () =>
                                    _loadNotifications(markReadOnLoad: true),
                              )
                            : !hasItems
                                ? RefreshIndicator(
                                    color: AppColors.primaryDarkDeep,
                                    onRefresh: () =>
                                        _loadNotifications(markReadOnLoad: true),
                                    child: ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 60),
                                        KaderNotifEmptyState(),
                                      ],
                                    ),
                                  )
                                : RefreshIndicator(
                                    color: AppColors.primaryDarkDeep,
                                    onRefresh: () =>
                                        _loadNotifications(markReadOnLoad: true),
                                    child: ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        4,
                                        16,
                                        32,
                                      ),
                                      itemCount: items.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 10),
                                      itemBuilder: (_, index) {
                                        final item = items[index];
                                        final highlight = item.isUnread ||
                                            _sessionUnreadIds.contains(item.id);
                                        return KaderRejectionNotifCard(
                                          notification: item,
                                          highlightUnread: highlight,
                                          onDeleteTap: () =>
                                              _onDeleteSingle(item),
                                        );
                                      },
                                    ),
                                  ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
