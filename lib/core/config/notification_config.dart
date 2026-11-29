import 'dart:ui';

/// Preset suara notifikasi kustom Prevanta.
/// Setiap preset memiliki Android Notification Channel ID tersendiri karena
/// Android 8+ mengunci properti suara secara permanen per Channel ID.
enum NotificationSoundPreset {
  prevantaChime(
    key: 'prevanta_chime',
    label: 'Lonceng Lembut Prevanta',
    description: 'Nada lonceng hangat & lembut (Bawaan)',
    androidChannelId: 'prevanta_posyandu_chime_v1',
    androidChannelName: 'Pengingat Posyandu (Lonceng Prevanta)',
    androidRawSound: 'prevanta_chime',
    iosSoundFile: 'prevanta_chime.wav',
  ),
  prevantaMelody(
    key: 'prevanta_melody',
    label: 'Melodi Posyandu',
    description: 'Alunan melodi singkat 3 nada yang ceria',
    androidChannelId: 'prevanta_posyandu_melody_v1',
    androidChannelName: 'Pengingat Posyandu (Melodi Posyandu)',
    androidRawSound: 'prevanta_melody',
    iosSoundFile: 'prevanta_melody.wav',
  ),
  systemDefault(
    key: 'default',
    label: 'Nada Standar HP',
    description: 'Mengikuti suara notifikasi bawaan perangkat',
    androidChannelId: 'prevanta_posyandu_default_v1',
    androidChannelName: 'Pengingat Posyandu (Standar HP)',
    androidRawSound: null,
    iosSoundFile: null,
  );

  final String key;
  final String label;
  final String description;
  final String androidChannelId;
  final String androidChannelName;
  final String? androidRawSound;
  final String? iosSoundFile;

  const NotificationSoundPreset({
    required this.key,
    required this.label,
    required this.description,
    required this.androidChannelId,
    required this.androidChannelName,
    required this.androidRawSound,
    required this.iosSoundFile,
  });

  static NotificationSoundPreset fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final preset in NotificationSoundPreset.values) {
      if (preset.key == normalized) return preset;
    }
    return NotificationSoundPreset.prevantaChime;
  }
}

/// Preferensi jenis pengingat acara Posyandu.
class ReminderPreferences {
  final bool realtime;
  final bool h3;
  final bool h1;
  final bool hariH;

  const ReminderPreferences({
    this.realtime = true,
    this.h3 = true,
    this.h1 = true,
    this.hariH = true,
  });

  ReminderPreferences copyWith({
    bool? realtime,
    bool? h3,
    bool? h1,
    bool? hariH,
  }) {
    return ReminderPreferences(
      realtime: realtime ?? this.realtime,
      h3: h3 ?? this.h3,
      h1: h1 ?? this.h1,
      hariH: hariH ?? this.hariH,
    );
  }

  Map<String, dynamic> toJson() => {
        'realtime': realtime,
        'h3': h3,
        'h1': h1,
        'hari_h': hariH,
      };

  factory ReminderPreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReminderPreferences();
    return ReminderPreferences(
      realtime: json['realtime'] is bool ? json['realtime'] as bool : true,
      h3: json['h3'] is bool ? json['h3'] as bool : true,
      h1: json['h1'] is bool ? json['h1'] as bool : true,
      hariH: json['hari_h'] is bool ? json['hari_h'] as bool : true,
    );
  }
}

/// Representasi ringkas jadwal Posyandu untuk sinkronisasi reminder lokal (Orang Tua & Kader).
class ReminderScheduleItem {
  final int id;
  final String jenisKegiatan;
  final String tanggal; // YYYY-MM-DD
  final String waktuMulai; // HH:mm
  final String? waktuSelesai; // HH:mm
  final String waktuLabel; // "08.00 - 11.30 WIB"
  final String? lokasi;
  final String? keterangan;

  const ReminderScheduleItem({
    required this.id,
    required this.jenisKegiatan,
    required this.tanggal,
    this.waktuMulai = '08:00',
    this.waktuSelesai = '11:30',
    this.waktuLabel = '08.00 - 11.30 WIB',
    this.lokasi,
    this.keterangan,
  });

  String get lokasiEfektif =>
      (lokasi != null && lokasi!.trim().isNotEmpty) ? lokasi!.trim() : 'Posyandu Terpadu';

  /// Signature untuk mendeteksi apakah jadwal mengalami perubahan saat Diff & Reconcile.
  String get signature => '$tanggal|$waktuMulai|${waktuSelesai ?? ''}|$lokasiEfektif|$jenisKegiatan';

  DateTime? get tanggalDate {
    if (tanggal.trim().isEmpty) return null;
    try {
      final parsed = DateTime.parse(tanggal.trim());
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      return null;
    }
  }

  factory ReminderScheduleItem.fromJson(Map<String, dynamic> json) {
    final mulai = (json['waktu_mulai'] ?? '08:00').toString().trim();
    final selesai = json['waktu_selesai']?.toString().trim();
    final rawLabel = json['waktu_label']?.toString().trim();

    String computedLabel;
    if (rawLabel != null && rawLabel.isNotEmpty) {
      computedLabel = rawLabel;
    } else {
      final mDot = mulai.length >= 5 ? mulai.substring(0, 5).replaceAll(':', '.') : '08.00';
      if (selesai != null && selesai.isNotEmpty) {
        final sDot = selesai.length >= 5 ? selesai.substring(0, 5).replaceAll(':', '.') : '11.30';
        computedLabel = '$mDot - $sDot WIB';
      } else {
        computedLabel = '$mDot WIB - Selesai';
      }
    }

    return ReminderScheduleItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      jenisKegiatan: (json['jenis_kegiatan'] ?? 'Kegiatan Posyandu').toString().trim(),
      tanggal: (json['tanggal'] ?? '').toString().trim(),
      waktuMulai: mulai.length >= 5 ? mulai.substring(0, 5) : '08:00',
      waktuSelesai: (selesai != null && selesai.length >= 5) ? selesai.substring(0, 5) : null,
      waktuLabel: computedLabel,
      lokasi: json['lokasi']?.toString().trim(),
      keterangan: json['keterangan']?.toString().trim(),
    );
  }
}

class NotificationConfig {
  NotificationConfig._();

  static const Color accentColor = Color(0xFFA63A55);
  static const String androidSmallIcon = 'ic_stat_prevanta';

  // Stage code untuk deterministic ID (sama persis dengan backend Laravel)
  static const int stageRealtime = 0;
  static const int stageH3 = 1; // H-3 jam 08:00
  static const int stageH1 = 2; // H-1 malam jam 19:00
  static const int stageHariH = 3; // Hari-H pagi jam 06:30

  static const int testNotificationId = 999901;

  static int deterministicId(int jadwalId, int stageCode) => (jadwalId * 10) + stageCode;

  static List<int> scheduledIdsForJadwal(int jadwalId) => [
        deterministicId(jadwalId, stageH3),
        deterministicId(jadwalId, stageH1),
        deterministicId(jadwalId, stageHariH),
      ];

  static String formatTanggalIndonesia(DateTime date) {
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const bulan = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${hari[date.weekday - 1]}, ${date.day} ${bulan[date.month]} ${date.year}';
  }

  static ({String title, String body, String type}) buildReminderCopy(
    ReminderScheduleItem item,
    int stageCode,
  ) {
    final tglDate = item.tanggalDate;
    final tglLabel = tglDate != null ? formatTanggalIndonesia(tglDate) : item.tanggal;

    switch (stageCode) {
      case stageH3:
        return (
          type: 'reminder_h3',
          title: '3 Hari Lagi: Jadwal Posyandu',
          body: 'Jangan lupa, ${item.jenisKegiatan} di ${item.lokasiEfektif} pada $tglLabel (${item.waktuLabel}).',
        );
      case stageH1:
        return (
          type: 'reminder_h1',
          title: 'Besok Ada Acara Posyandu!',
          body: 'Besok $tglLabel pukul ${item.waktuLabel} ada ${item.jenisKegiatan} di ${item.lokasiEfektif}. Jangan lupa siapkan buku KMS ya!',
        );
      case stageHariH:
      default:
        return (
          type: 'reminder_hari_h',
          title: 'Hari Ini: Waktunya ke Posyandu!',
          body: '${item.jenisKegiatan} dimulai pukul ${item.waktuLabel} di ${item.lokasiEfektif}. Yuk, hadiri kegiatan Posyandu hari ini!',
        );
    }
  }
}