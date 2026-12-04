import 'balita_verifikasi.dart';

/// Satu pilihan tindak lanjut / intervensi pada popup pemeriksaan bidan.
class TindakLanjutItem {
  final String id;
  final String judul;
  final String deskripsi;

  const TindakLanjutItem({
    required this.id,
    required this.judul,
    required this.deskripsi,
  });
}

/// Aksi akhir yang dipilih Bidan pada bottom sheet pemeriksaan.
enum PemeriksaanAksi { sahkan, tolak }

/// Hasil terstruktur dari [showPemeriksaanSheet].
class PemeriksaanSheetResult {
  final PemeriksaanAksi aksi;
  final PemeriksaanBidan? data;

  const PemeriksaanSheetResult.sahkan(PemeriksaanBidan this.data)
      : aksi = PemeriksaanAksi.sahkan;

  const PemeriksaanSheetResult.tolak()
      : aksi = PemeriksaanAksi.tolak,
        data = null;
}

/// Hasil yang dikembalikan popup saat bidan menekan "Sahkan Data".
class PemeriksaanBidan {
  final StatusGizi status; // klasifikasi akhir pilihan bidan
  final String catatan;
  final Set<String> tindakLanjut; // kumpulan id TindakLanjutItem

  const PemeriksaanBidan({
    required this.status,
    required this.catatan,
    required this.tindakLanjut,
  });
}

/// id item yang terkunci otomatis saat status Sangat Pendek.
const String kRujukanId = 'rujukan';

const List<TindakLanjutItem> _semuaTindakLanjut = [
  TindakLanjutItem(
    id: kRujukanId,
    judul: 'Rujukan Medis Puskesmas',
    deskripsi:
        'Pemeriksaan konfirmasi Z-score & tata laksana etiologi medis (Sp.A/Dokter Umum Puskesmas).',
  ),
  TindakLanjutItem(
    id: 'pmt',
    judul: 'PMT Pemulihan Protein Hewani',
    deskripsi:
        'Pemberian makanan tambahan berbasis protein hewani (telur, ikan, hati ayam) setiap hari.',
  ),
  TindakLanjutItem(
    id: 'konseling',
    judul: 'Konseling Gizi & Pola Asuh',
    deskripsi:
        'Edukasi ASI eksklusif / MP-ASI, PHBS, dan sanitasi kepada ibu atau pengasuh.',
  ),
  TindakLanjutItem(
    id: 'kunjungan',
    judul: 'Kunjungan Rumah & Penimbangan Ulang',
    deskripsi:
        'Pemantauan 2 minggu ke depan untuk menilai perkembangan berat dan panjang badan.',
  ),
];

/// Daftar tindak lanjut yang ditampilkan untuk status tertentu.
List<TindakLanjutItem> tindakLanjutUntuk(StatusGizi status) {
  return status == StatusGizi.normal ? const [] : _semuaTindakLanjut;
}

/// Item yang otomatis tercentang untuk status tertentu.
Set<String> tindakLanjutDefault(StatusGizi status) {
  switch (status) {
    case StatusGizi.normal:
      return <String>{};
    case StatusGizi.pendek:
      return <String>{'pmt', 'konseling'};
    case StatusGizi.sangatPendek:
      return <String>{kRujukanId, 'pmt', 'konseling'};
  }
}

/// Teks template untuk tombol "+ Normal / + Pendek / + Sangat Pendek".
String templateCatatan(StatusGizi status) {
  switch (status) {
    case StatusGizi.normal:
      return 'Pertumbuhan baik. Lanjutkan pola makan gizi seimbang dan penimbangan rutin setiap bulan.';
    case StatusGizi.pendek:
      return 'Berikan edukasi gizi seimbang, PMT pemulihan protein hewani, dan evaluasi ulang 2 minggu ke depan.';
    case StatusGizi.sangatPendek:
      return 'Rujuk ke Puskesmas untuk konfirmasi medis, berikan PMT pemulihan, konseling gizi ibu, dan pantau ketat setiap 2 minggu.';
  }
}