enum StatusGizi { normal, pendek, sangatPendek }

enum JenisKelamin { lakiLaki, perempuan }

/// Data satu balita pada halaman Verifikasi dan Pemantauan Bidan.
class BalitaVerifikasi {
  final String id;
  final String nama;
  final String namaIbu;
  final String nik;
  final int umurBulan;
  final JenisKelamin jenisKelamin;
  final String tanggalUkur; // contoh: '21 Okt 2026'
  final double pbTb; // cm
  final double bb; // kg
  final double lila; // cm
  final double zScore; // contoh: -3.12
  final StatusGizi status;
  final bool sudahSah;
  final String? fotoAsset; // null -> pakai ikon default
  final int? pengukuranId;
  final String? alamat;
  final String? catatanPenyuluhan;
  final String? tindakLanjut;

  const BalitaVerifikasi({
    required this.id,
    required this.nama,
    required this.namaIbu,
    required this.nik,
    required this.umurBulan,
    required this.jenisKelamin,
    required this.tanggalUkur,
    required this.pbTb,
    required this.bb,
    required this.lila,
    required this.zScore,
    required this.status,
    this.sudahSah = false,
    this.fotoAsset,
    this.pengukuranId,
    this.alamat,
    this.catatanPenyuluhan,
    this.tindakLanjut,
  });

  BalitaVerifikasi copyWith({
    StatusGizi? status,
    bool? sudahSah,
    String? catatanPenyuluhan,
    String? tindakLanjut,
    double? pbTb,
    double? bb,
    double? lila,
    double? zScore,
  }) {
    return BalitaVerifikasi(
      id: id,
      nama: nama,
      namaIbu: namaIbu,
      nik: nik,
      umurBulan: umurBulan,
      jenisKelamin: jenisKelamin,
      tanggalUkur: tanggalUkur,
      pbTb: pbTb ?? this.pbTb,
      bb: bb ?? this.bb,
      lila: lila ?? this.lila,
      zScore: zScore ?? this.zScore,
      status: status ?? this.status,
      sudahSah: sudahSah ?? this.sudahSah,
      fotoAsset: fotoAsset,
      pengukuranId: pengukuranId,
      alamat: alamat,
      catatanPenyuluhan: catatanPenyuluhan ?? this.catatanPenyuluhan,
      tindakLanjut: tindakLanjut ?? this.tindakLanjut,
    );
  }

  String get zScoreLabel => '${zScore.toStringAsFixed(2)} SD';

  /// Inisial huruf pertama nama balita (misal: 'A' untuk 'aselole')
  String get inisial =>
      nama.trim().isNotEmpty ? nama.trim()[0].toUpperCase() : 'B';

  /// Nilai pembantu untuk pengurutan tanggal pengukuran (terlama ke terbaru)
  DateTime get tanggalUkurDateTime {
    if (tanggalUkur.isEmpty || tanggalUkur == '-') {
      return DateTime(2099);
    }
    // Coba parse ISO standar jika format yyyy-MM-dd
    final direct = DateTime.tryParse(tanggalUkur);
    if (direct != null) return direct;

    // Parsing format lokal 'dd MMM yyyy' seperti '20 Okt 2026'
    try {
      final parts = tanggalUkur.trim().split(' ');
      if (parts.length >= 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final year = int.tryParse(parts[2]) ?? 2026;
        final monthStr = parts[1].toLowerCase();
        const monthMap = {
          'jan': 1,
          'feb': 2,
          'mar': 3,
          'apr': 4,
          'mei': 5,
          'may': 5,
          'jun': 6,
          'jul': 7,
          'agu': 8,
          'aug': 8,
          'sep': 9,
          'okt': 10,
          'oct': 10,
          'nov': 11,
          'des': 12,
          'dec': 12,
        };
        final prefix = monthStr.length >= 3 ? monthStr.substring(0, 3) : monthStr;
        final month = monthMap[prefix] ?? 1;
        return DateTime(year, month, day);
      }
    } catch (_) {}
    return DateTime(2099);
  }

  /// Key unik kartu verifikasi (pengukuranId jika ada, atau id balita)
  String get cardKey => pengukuranId != null ? 'p_$pengukuranId' : 'b_$id';

  /// Memeriksa apakah balita sudah diukur oleh kader/posyandu
  bool get sudahDiukur =>
      pengukuranId != null &&
      tanggalUkur.trim() != '-' &&
      tanggalUkur.isNotEmpty &&
      (pbTb > 0 || bb > 0);

  factory BalitaVerifikasi.fromJson(Map<String, dynamic> json) {
    final jk = (json['jenis_kelamin']?.toString().toUpperCase() == 'L')
        ? JenisKelamin.lakiLaki
        : JenisKelamin.perempuan;

    StatusGizi st = StatusGizi.normal;
    final statusStr = json['status_pertumbuhan']?.toString().toLowerCase() ??
        json['status']?.toString().toLowerCase() ??
        'normal';
    if (statusStr.contains('sangat') || statusStr.contains('danger')) {
      st = StatusGizi.sangatPendek;
    } else if (statusStr.contains('pendek') || statusStr.contains('warning')) {
      st = StatusGizi.pendek;
    }

    final verifStatus = json['verifikasi_status']?.toString().toLowerCase() ??
        json['status_verifikasi']?.toString().toLowerCase();
    final bool isSah = verifStatus == 'terverifikasi' ||
        json['sudah_sah'] == true ||
        json['sudahSah'] == true;

    return BalitaVerifikasi(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      namaIbu: json['nama_ibu']?.toString() ??
          json['orang_tua']?['user']?['nama']?.toString() ??
          json['ibu']?.toString() ??
          '-',
      nik: json['nik']?.toString() ?? '',
      umurBulan: (json['umur_bulan'] as num?)?.toInt() ?? 0,
      jenisKelamin: jk,
      tanggalUkur: json['tanggal_ukur']?.toString() ??
          json['tanggal_pengukuran']?.toString() ??
          '-',
      pbTb: (json['pb_tb'] as num?)?.toDouble() ??
          (json['tinggi_badan'] as num?)?.toDouble() ??
          0.0,
      bb: (json['bb'] as num?)?.toDouble() ??
          (json['berat_badan'] as num?)?.toDouble() ??
          0.0,
      lila: (json['lila'] as num?)?.toDouble() ??
          (json['lingkar_lengan_atas'] as num?)?.toDouble() ??
          0.0,
      zScore: (json['z_score'] as num?)?.toDouble() ?? 0.0,
      status: st,
      sudahSah: isSah,
      pengukuranId: (json['pengukuran_id'] as num?)?.toInt(),
      alamat: json['alamat']?.toString(),
      catatanPenyuluhan: json['catatan_penyuluhan']?.toString(),
      tindakLanjut: json['tindak_lanjut']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'nama_ibu': namaIbu,
      'nik': nik,
      'umur_bulan': umurBulan,
      'jenis_kelamin': jenisKelamin == JenisKelamin.lakiLaki ? 'L' : 'P',
      'tanggal_ukur': tanggalUkur,
      'pb_tb': pbTb,
      'bb': bb,
      'lila': lila,
      'z_score': zScore,
      'status': status.name,
      'sudah_sah': sudahSah,
      'pengukuran_id': pengukuranId,
      'alamat': alamat,
      'catatan_penyuluhan': catatanPenyuluhan,
      'tindak_lanjut': tindakLanjut,
    };
  }
}

/// Data riil hasil dump database `prevanta` (tabel balita, orang_tua, users, pengukuran, verifikasi).
const List<BalitaVerifikasi> realBalitaVerifikasi = [
  BalitaVerifikasi(
    id: '1',
    nama: 'aselole',
    namaIbu: 'revalino (Wali)',
    nik: '0987654321234567',
    umurBulan: 1,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '21 Okt 2026',
    pbTb: 87.50,
    bb: 12.40,
    lila: 14.80,
    zScore: 1.63, // atau 16.32 z-score di DB (status: normal)
    status: StatusGizi.normal,
    sudahSah: true, // terverifikasi pada 2026-10-21 oleh Bidan Mawar
    pengukuranId: 2,
    alamat: 'sinari',
    tindakLanjut: 'tidak_perlu',
  ),
  BalitaVerifikasi(
    id: '2',
    nama: 'rey',
    namaIbu: 'kevin',
    nik: '1234567890123456',
    umurBulan: 1,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '-',
    pbTb: 0.0,
    bb: 0.0,
    lila: 0.0,
    zScore: 0.0,
    status: StatusGizi.normal,
    sudahSah: false, // belum pernah diukur di posyandu
    alamat: 'malang',
  ),
  BalitaVerifikasi(
    id: '3',
    nama: 'angkasa',
    namaIbu: 'kevin',
    nik: '1224162211255121',
    umurBulan: 2,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '24 Okt 2026',
    pbTb: 55.80,
    bb: 4.50,
    lila: 11.20,
    zScore: -2.15,
    status: StatusGizi.pendek,
    sudahSah: false, // menunggu verifikasi bidan
    pengukuranId: 3,
    alamat: 'ngopak',
  ),
  BalitaVerifikasi(
    id: '4',
    nama: 'jakfkjnajfn@@@',
    namaIbu: 'kevin',
    nik: '1221212121212121',
    umurBulan: 4,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '24 Okt 2026',
    pbTb: 58.50,
    bb: 5.10,
    lila: 10.80,
    zScore: -3.25,
    status: StatusGizi.sangatPendek,
    sudahSah: false, // menunggu verifikasi rujukan bidan
    pengukuranId: 4,
    alamat: 'jombang',
  ),
  BalitaVerifikasi(
    id: '5',
    nama: 'Aep',
    namaIbu: 'revalino (Wali)',
    nik: '9898797987899876',
    umurBulan: 56,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '20 Okt 2026',
    pbTb: 104.20,
    bb: 16.50,
    lila: 15.60,
    zScore: -0.65,
    status: StatusGizi.normal,
    sudahSah: true,
    pengukuranId: 1,
    alamat: 'mastrip, jember',
    tindakLanjut: 'tidak_perlu',
  ),
  BalitaVerifikasi(
    id: '6',
    nama: 'Aep Syaefulloh',
    namaIbu: 'Aep',
    nik: '1234567891234567',
    umurBulan: 6,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '24 Okt 2026',
    pbTb: 63.80,
    bb: 6.90,
    lila: 12.40,
    zScore: -2.40,
    status: StatusGizi.pendek,
    sudahSah: false, // menunggu verifikasi bidan
    pengukuranId: 5,
    alamat: 'Jember',
  ),
];

/// Alias untuk kompatibilitas mundur
const List<BalitaVerifikasi> dummyBalitaVerifikasi = realBalitaVerifikasi;