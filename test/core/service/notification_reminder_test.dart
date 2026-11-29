import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/core/config/notification_config.dart';

void main() {
  group('NotificationConfig & Reminder Models', () {
    test('deterministicId generates unique IDs per jadwal and stage', () {
      expect(NotificationConfig.deterministicId(12, NotificationConfig.stageRealtime), 120);
      expect(NotificationConfig.deterministicId(12, NotificationConfig.stageH3), 121);
      expect(NotificationConfig.deterministicId(12, NotificationConfig.stageH1), 122);
      expect(NotificationConfig.deterministicId(12, NotificationConfig.stageHariH), 123);
      expect(NotificationConfig.scheduledIdsForJadwal(12), [121, 122, 123]);
    });

    test('NotificationSoundPreset maps keys to distinct Android channel IDs', () {
      expect(
        NotificationSoundPreset.fromKey('prevanta_chime').androidChannelId,
        'prevanta_posyandu_chime_v1',
      );
      expect(
        NotificationSoundPreset.fromKey('prevanta_melody').androidChannelId,
        'prevanta_posyandu_melody_v1',
      );
      expect(
        NotificationSoundPreset.fromKey('default').androidChannelId,
        'prevanta_posyandu_default_v1',
      );
      expect(
        NotificationSoundPreset.fromKey('unknown_key'),
        NotificationSoundPreset.prevantaChime,
      );
    });

    test('ReminderScheduleItem signature detects date, time, or location changes', () {
      final original = ReminderScheduleItem.fromJson({
        'id': 5,
        'jenis_kegiatan': 'Bulan Imunisasi',
        'tanggal': '2026-12-03',
        'waktu_mulai': '08:00',
        'waktu_selesai': '11:30',
        'waktu_label': '08.00 - 11.30 WIB',
        'lokasi': 'Posyandu Mawar',
      });

      final movedDate = ReminderScheduleItem.fromJson({
        'id': 5,
        'jenis_kegiatan': 'Bulan Imunisasi',
        'tanggal': '2026-12-05',
        'waktu_mulai': '08:00',
        'waktu_selesai': '11:30',
        'lokasi': 'Posyandu Mawar',
      });

      final movedTime = ReminderScheduleItem.fromJson({
        'id': 5,
        'jenis_kegiatan': 'Bulan Imunisasi',
        'tanggal': '2026-12-03',
        'waktu_mulai': '09:00',
        'waktu_selesai': '12:00',
        'lokasi': 'Posyandu Mawar',
      });

      expect(original.signature, isNot(equals(movedDate.signature)));
      expect(original.signature, isNot(equals(movedTime.signature)));
      expect(original.waktuLabel, '08.00 - 11.30 WIB');
    });

    test('buildReminderCopy produces friendly Indonesian copy for H-3, H-1, Hari-H', () {
      const item = ReminderScheduleItem(
        id: 12,
        jenisKegiatan: 'Imunisasi Vitamin A',
        tanggal: '2026-12-03',
        waktuMulai: '08:00',
        waktuSelesai: '11:30',
        waktuLabel: '08.00 - 11.30 WIB',
        lokasi: 'Puskesmas Pembantu Sukamaju',
      );

      final h3 = NotificationConfig.buildReminderCopy(item, NotificationConfig.stageH3);
      final h1 = NotificationConfig.buildReminderCopy(item, NotificationConfig.stageH1);
      final hariH = NotificationConfig.buildReminderCopy(item, NotificationConfig.stageHariH);

      expect(h3.title, contains('3 Hari Lagi'));
      expect(h3.body, contains('Kamis, 3 Desember 2026'));
      expect(h1.title, contains('Besok'));
      expect(h1.body, contains('buku KMS'));
      expect(hariH.title, contains('Hari Ini'));
      expect(hariH.body, contains('08.00 - 11.30 WIB'));
    });

    test('ReminderPreferences serializes and deserializes cleanly', () {
      const prefs = ReminderPreferences(realtime: true, h3: false, h1: true, hariH: true);
      final restored = ReminderPreferences.fromJson(prefs.toJson());
      expect(restored.realtime, isTrue);
      expect(restored.h3, isFalse);
      expect(restored.h1, isTrue);
      expect(restored.hariH, isTrue);
    });
  });
}
