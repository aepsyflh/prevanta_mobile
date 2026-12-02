import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/config/notification_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/service/local_reminder_service.dart';
import 'package:prevanta_mobile/core/service/notification_preference_service.dart';
import 'package:prevanta_mobile/core/service/push_notification_service.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';

/// Dialog pra-izin sopan (tampil 1x setelah login di Dashboard Orang Tua / Jadwal Kader).
Future<void> showNotificationPermissionPrePrompt(BuildContext context) async {
  final prefs = NotificationPreferenceService.instance;
  if (await prefs.hasShownPrePrompt()) return;

  final alreadyEnabled =
      await LocalReminderService.instance.areNotificationsEnabled();
  await prefs.markPrePromptShown();
  if (alreadyEnabled) {
    await PushNotificationService.instance.requestPermissionAndSync();
    return;
  }

  if (!context.mounted) return;

  final allow = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xFFFDE8E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: AppColors.primaryDark,
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aktifkan Pengingat Posyandu',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1B1C),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Izinkan Prevanta menampilkan pop-up pengingat jadwal Posyandu secara real-time serta pengingat H-3, H-1 malam, dan pagi Hari-H agar acara tidak terlewat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              height: 1.45,
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Nanti Saja',
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Aktifkan',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  if (allow == true) {
    await PushNotificationService.instance.requestPermissionAndSync();
  }
}

/// Membuka Bottom Sheet Pengaturan Pengingat & Suara Kustom.
Future<void> showNotifikasiSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const NotifikasiSettingsSheet(),
  );
}

class NotifikasiSettingsSheet extends StatefulWidget {
  const NotifikasiSettingsSheet({super.key});

  @override
  State<NotifikasiSettingsSheet> createState() =>
      _NotifikasiSettingsSheetState();
}

class _NotifikasiSettingsSheetState extends State<NotifikasiSettingsSheet> {
  final _prefs = NotificationPreferenceService.instance;
  final _local = LocalReminderService.instance;
  final _push = PushNotificationService.instance;

  bool _loading = true;
  bool _saving = false;
  bool _sendingServerTest = false;
  bool _permissionGranted = true;
  int _pendingCount = 0;

  NotificationSoundPreset _selectedSound = NotificationSoundPreset.prevantaChime;
  ReminderPreferences _reminderPrefs = const ReminderPreferences();

  String get _targetRoute => _push.routeForRole(AuthService.currentUser?.role);

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final sound = await _prefs.getSoundPreset();
    final remPrefs = await _prefs.getReminderPreferences();
    final enabled = await _local.areNotificationsEnabled();
    final pending = await _local.getPendingCount();
    if (!mounted) return;
    setState(() {
      _selectedSound = sound;
      _reminderPrefs = remPrefs;
      _permissionGranted = enabled;
      _pendingCount = pending;
      _loading = false;
    });
  }

  Future<void> _applyUpdate({
    NotificationSoundPreset? sound,
    ReminderPreferences? remPrefs,
  }) async {
    setState(() {
      _saving = true;
      if (sound != null) _selectedSound = sound;
      if (remPrefs != null) _reminderPrefs = remPrefs;
    });

    await _push.updatePreferencesAndResync(
      soundPreset: sound,
      reminderPrefs: remPrefs,
    );
    final pending = await _local.getPendingCount();

    if (!mounted) return;
    setState(() {
      _pendingCount = pending;
      _saving = false;
    });
  }

  Future<void> _requestPermission() async {
    final granted = await _push.requestPermissionAndSync();
    final pending = await _local.getPendingCount();
    if (!mounted) return;
    setState(() {
      _permissionGranted = granted;
      _pendingCount = pending;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Izin notifikasi berhasil diaktifkan!'
              : 'Izin notifikasi masih nonaktif. Aktifkan melalui Pengaturan HP -> Aplikasi -> Prevanta.',
        ),
        backgroundColor: granted ? AppColors.greenDark : AppColors.primaryDark,
      ),
    );
  }

  Future<void> _testLocalPopup() async {
    await _local.showTestNotification(
      soundOverride: _selectedSound,
      targetRoute: _targetRoute,
    );
  }

  Future<void> _testOfflineDelayed() async {
    await _local.scheduleDebugReminderInSeconds(
      seconds: 15,
      soundOverride: _selectedSound,
      targetRoute: _targetRoute,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Simulasi dijadwalkan 15 detik lagi. Coba minimize/tutup aplikasi atau matikan Wi-Fi untuk menguji!',
        ),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  Future<void> _testServerPush() async {
    setState(() => _sendingServerTest = true);
    final res = await _push.sendServerTestPush();
    if (!mounted) return;
    setState(() => _sendingServerTest = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.greenDark : AppColors.primaryDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        builder: (_, scrollController) {
          if (_loading) {
            return const SizedBox(
              height: 220,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              ),
            );
          }

          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengaturan Pengingat & Suara',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E1B1C),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Atur pop-up real-time, jadwal alarm, dan nada kustom Prevanta.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF7C7678)),
                        ),
                      ],
                    ),
                  ),
                  if (_saving)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryDark,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _permissionGranted
                      ? const Color(0xFFEFFAF3)
                      : const Color(0xFFFFFBEA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _permissionGranted
                        ? const Color(0xFFC6EBD4)
                        : const Color(0xFFF6E3A1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _permissionGranted
                          ? Icons.verified_rounded
                          : Icons.notifications_off_rounded,
                      color: _permissionGranted
                          ? const Color(0xFF1E7F45)
                          : const Color(0xFFB45309),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _permissionGranted
                                ? 'Notifikasi Pop-Up Aktif'
                                : 'Izin Notifikasi Belum Aktif',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _permissionGranted
                                  ? const Color(0xFF1E7F45)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                          Text(
                            _permissionGranted
                                ? '$_pendingCount pengingat lokal terjadwal siap berbunyi (tahan offline).'
                                : 'Aktifkan agar pop-up pengingat Posyandu bisa muncul di layar HP.',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_permissionGranted)
                      TextButton(
                        onPressed: _requestPermission,
                        child: const Text(
                          'Aktifkan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Suara Notifikasi Kustom',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E1B1C),
                ),
              ),
              const SizedBox(height: 8),
              ...NotificationSoundPreset.values.map((preset) {
                final selected = _selectedSound == preset;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => _applyUpdate(sound: preset),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFFFF1F3) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryDark
                              : const Color(0xFFEDE7E8),
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected
                                ? AppColors.primaryDark
                                : const Color(0xFF94A3B8),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  preset.label,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E1B1C),
                                  ),
                                ),
                                Text(
                                  preset.description,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF7C7678),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Pratinjau suara ini',
                            onPressed: () => _local.showTestNotification(
                              soundOverride: preset,
                              targetRoute: _targetRoute,
                            ),
                            icon: const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.primaryDark,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              const Text(
                'Jadwal Pengingat Otomatis',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E1B1C),
                ),
              ),
              const SizedBox(height: 6),
              _buildSwitchTile(
                title: 'Jadwal Baru, Perubahan & Pembatalan',
                subtitle: 'Pop-up real-time langsung saat Kader mengelola jadwal',
                value: _reminderPrefs.realtime,
                onChanged: (v) =>
                    _applyUpdate(remPrefs: _reminderPrefs.copyWith(realtime: v)),
              ),
              _buildSwitchTile(
                title: 'Pengingat H-3 (08:00 WIB)',
                subtitle: '3 hari sebelum acara Posyandu berlangsung',
                value: _reminderPrefs.h3,
                onChanged: (v) =>
                    _applyUpdate(remPrefs: _reminderPrefs.copyWith(h3: v)),
              ),
              _buildSwitchTile(
                title: 'Pengingat H-1 Malam (19:00 WIB)',
                subtitle: 'Malam sebelum acara agar sempat menyiapkan buku KMS',
                value: _reminderPrefs.h1,
                onChanged: (v) =>
                    _applyUpdate(remPrefs: _reminderPrefs.copyWith(h1: v)),
              ),
              _buildSwitchTile(
                title: 'Pengingat Hari-H Pagi (06:30 WIB)',
                subtitle: 'Pagi hari sebelum pelayanan Posyandu dimulai',
                value: _reminderPrefs.hariH,
                onChanged: (v) =>
                    _applyUpdate(remPrefs: _reminderPrefs.copyWith(hariH: v)),
              ),
              const SizedBox(height: 18),
              const Text(
                'Uji Coba Notifikasi',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E1B1C),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _testLocalPopup,
                  icon: const Icon(Icons.notifications_active_outlined, size: 18),
                  label: const Text('Tes Pop-Up & Suara Sekarang'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _sendingServerTest ? null : _testServerPush,
                      icon: _sendingServerTest
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_done_outlined, size: 16),
                      label: const Text(
                        'Tes Push FCM',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primaryDark),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _testOfflineDelayed,
                      icon: const Icon(Icons.timer_outlined, size: 16),
                      label: const Text(
                        'Simulasi +15 Dtk',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tips HP Xiaomi / Oppo / Vivo: Jika pengingat terasa tertunda saat layar mati, pilih "Tanpa Pembatasan Baterai" untuk aplikasi Prevanta di Pengaturan HP.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      activeTrackColor: AppColors.primaryDark,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E1B1C),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11.5, color: Color(0xFF7C7678)),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
