enum StatusGizi { normal, pendek, sangatPendek }

enum JenisKelamin { lakiLaki, perempuan }

/// Data satu balita pada halaman Verifikasi.
class BalitaVerifikasi {
  final String id;
  final String nama;
  final String namaIbu;
  final String nik;
  final int umurBulan;
  final JenisKelamin jenisKelamin;
  final String tanggalUkur; // contoh: '24 Okt 2025'
  final double pbTb; // cm
  final double bb; // kg
  final double lila; // cm
  final double zScore; // contoh: -3.12
  final StatusGizi status;
  final bool sudahSah;
  final String? fotoAsset; // null -> pakai ikon default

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
  });

  BalitaVerifikasi copyWith({StatusGizi? status, bool? sudahSah}) {
    return BalitaVerifikasi(
      id: id,
      nama: nama,
      namaIbu: namaIbu,
      nik: nik,
      umurBulan: umurBulan,
      jenisKelamin: jenisKelamin,
      tanggalUkur: tanggalUkur,
      pbTb: pbTb,
      bb: bb,
      lila: lila,
      zScore: zScore,
      status: status ?? this.status,
      sudahSah: sudahSah ?? this.sudahSah,
      fotoAsset: fotoAsset,
    );
  }

  String get zScoreLabel => '${zScore.toStringAsFixed(2)} SD';
}

/// Data contoh. Ganti dengan data dari API / database kamu.
const List<BalitaVerifikasi> dummyBalitaVerifikasi = [
  BalitaVerifikasi(
    id: '1',
    nama: 'Muhammad Arka Pratama',
    namaIbu: 'Ny. Rina Marlina',
    nik: '3204281904240001',
    umurBulan: 18,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '24 Okt 2025',
    pbTb: 77.8,
    bb: 8.45,
    lila: 12.8,
    zScore: -3.12,
    status: StatusGizi.sangatPendek,
  ),
  BalitaVerifikasi(
    id: '2',
    nama: 'Naura Khadijah',
    namaIbu: 'Ny. Siti Aminah',
    nik: '3204285507240002',
    umurBulan: 15,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '24 Okt 2025',
    pbTb: 76.5,
    bb: 9.2,
    lila: 14.1,
    zScore: -0.85,
    status: StatusGizi.normal,
  ),
  BalitaVerifikasi(
    id: '3',
    nama: 'Kenzo Pratama',
    namaIbu: 'Ny. Kartika Sari',
    nik: '3204281209240003',
    umurBulan: 9,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '24 Okt 2025',
    pbTb: 68.1,
    bb: 7.6,
    lila: 13.2,
    zScore: -2.20,
    status: StatusGizi.pendek,
  ),
  BalitaVerifikasi(
    id: '4',
    nama: 'Kenzo Al-Fatih',
    namaIbu: 'Ny. Rahma Yuni',
    nik: '3204282508230004',
    umurBulan: 22,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '23 Okt 2025',
    pbTb: 80.2,
    bb: 10.1,
    lila: 13.9,
    zScore: -2.10,
    status: StatusGizi.pendek,
    sudahSah: true,
  ),
  BalitaVerifikasi(
    id: '5',
    nama: 'Aisyah Putri',
    namaIbu: 'Ny. Dewi Lestari',
    nik: '3204284401240005',
    umurBulan: 30,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '23 Okt 2025',
    pbTb: 89.0,
    bb: 12.0,
    lila: 15.0,
    zScore: -0.40,
    status: StatusGizi.normal,
  ),
  BalitaVerifikasi(
    id: '6',
    nama: 'Rafa Alvaro',
    namaIbu: 'Ny. Lilis Suryani',
    nik: '3204281102230006',
    umurBulan: 36,
    jenisKelamin: JenisKelamin.lakiLaki,
    tanggalUkur: '22 Okt 2025',
    pbTb: 90.5,
    bb: 12.6,
    lila: 14.6,
    zScore: -3.40,
    status: StatusGizi.sangatPendek,
  ),
  BalitaVerifikasi(
    id: '7',
    nama: 'Zahra Nabila',
    namaIbu: 'Ny. Ratna Wulan',
    nik: '3204286003240007',
    umurBulan: 12,
    jenisKelamin: JenisKelamin.perempuan,
    tanggalUkur: '22 Okt 2025',
    pbTb: 74.0,
    bb: 8.9,
    lila: 13.8,
    zScore: 0.30,
    status: StatusGizi.normal,
    sudahSah: true,
  ),
];