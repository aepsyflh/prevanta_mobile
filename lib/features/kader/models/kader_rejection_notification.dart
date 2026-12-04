/// Model 1 item notifikasi penolakan pengukuran balita dari Bidan untuk role Kader.
class KaderRejectionNotification {
  final String id;
  final String namaBalita;
  final String nikBalita;
  final String tanggalPengukuran;
  final String createdAt;
  final bool isUnread;

  const KaderRejectionNotification({
    required this.id,
    required this.namaBalita,
    required this.nikBalita,
    required this.tanggalPengukuran,
    required this.createdAt,
    required this.isUnread,
  });

  factory KaderRejectionNotification.fromJson(Map<String, dynamic> json) {
    return KaderRejectionNotification(
      id: json['id']?.toString() ?? '',
      namaBalita: json['nama_balita']?.toString() ?? '-',
      nikBalita: json['nik_balita']?.toString() ?? '-',
      tanggalPengukuran: json['tanggal_pengukuran']?.toString() ?? '-',
      createdAt: json['created_at']?.toString() ?? '',
      isUnread: json['is_unread'] == true,
    );
  }

  KaderRejectionNotification copyWith({
    bool? isUnread,
  }) {
    return KaderRejectionNotification(
      id: id,
      namaBalita: namaBalita,
      nikBalita: nikBalita,
      tanggalPengukuran: tanggalPengukuran,
      createdAt: createdAt,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
