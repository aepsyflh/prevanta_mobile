/// Level warna: 'danger' (merah) | 'ok' (hijau) | 'warning' (kuning) | 'info' (biru)

class AnakRingkasModel {
  final int id;
  final String nama;
  final String nik;
  final String usiaLabel; // '18 Bulan'
  final String jenisKelaminLabel; // 'Laki-laki'
  final String infoPosyandu; // 'Posyandu Mawar Melati • Data tersinkronisasi KMS'

  const AnakRingkasModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.usiaLabel,
    required this.jenisKelaminLabel,
    required this.infoPosyandu,
  });
}

class MetrikModel {
  final double nilai;
  final int digits;
  final String unit;
  final String footerLabel; // 'Z-Score TB/U'
  final String footerNilai; // '-3.12 SD'
  final String badge; // 'Sangat Pendek'
  final String level;
  final String ringkas; // teks kecil di kartu lama, mis. '-3.15 SD'

  const MetrikModel({
    required this.nilai,
    this.digits = 1,
    required this.unit,
    required this.footerLabel,
    required this.footerNilai,
    required this.badge,
    required this.level,
    required this.ringkas,
  });

  /// Format Indonesia: 77,8
  String get nilaiTeks => nilai.toStringAsFixed(digits).replaceAll('.', ',');
}

class PemeriksaanModel {
  final int usiaBulan;
  final String judul;
  final String tanggalLokasi;
  final String verifikator;
  final bool terbaru;
  final MetrikModel tb;
  final MetrikModel bb;
  final MetrikModel lila;
  final MetrikModel lk;

  const PemeriksaanModel({
    required this.usiaBulan,
    required this.judul,
    required this.tanggalLokasi,
    required this.verifikator,
    this.terbaru = false,
    required this.tb,
    required this.bb,
    required this.lila,
    required this.lk,
  });
}

enum JenisImunisasi { vitamin, obat, vaksin, polio, bcg }

class ImunisasiModel {
  final String nama;
  final String keterangan;
  final String status; // 'Diberikan'
  final JenisImunisasi jenis;
  final String tanggal;
  final String usiaLabel;
  final String petugas;
  final String jabatan;

  const ImunisasiModel({
    required this.nama,
    required this.keterangan,
    this.status = 'Diberikan',
    required this.jenis,
    required this.tanggal,
    required this.usiaLabel,
    required this.petugas,
    required this.jabatan,
  });
}

class RiwayatDashboardModel {
  final String posyanduNama;
  final int notifCount;
  final String statusPendampingan;
  final AnakRingkasModel anakAktif;
  final List<AnakRingkasModel> daftarAnak;
  final List<PemeriksaanModel> pengukuran;
  final List<ImunisasiModel> imunisasi;
  final String diperbaruiLabel;

  const RiwayatDashboardModel({
    required this.posyanduNama,
    required this.notifCount,
    required this.statusPendampingan,
    required this.anakAktif,
    required this.daftarAnak,
    required this.pengukuran,
    required this.imunisasi,
    required this.diperbaruiLabel,
  });
}