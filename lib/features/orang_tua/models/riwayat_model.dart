/// Level warna: 'danger' (merah) | 'ok' (hijau) | 'warning' (kuning) | 'info' (biru)

class AnakRingkasModel {
  final int id;
  final String nama;
  final String nik;
  final String usiaLabel; // '18 Bulan'
  final String jenisKelaminLabel; // 'Laki-laki'
  final String infoPosyandu; // 'Posyandu Mawar Melati • Data tersinkronisasi KMS'
  final String? fotoProfil;

  const AnakRingkasModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.usiaLabel,
    required this.jenisKelaminLabel,
    required this.infoPosyandu,
    this.fotoProfil,
  });

  bool get isLakiLaki =>
      jenisKelaminLabel.toLowerCase().contains('laki') ||
      jenisKelaminLabel.toUpperCase() == 'L';

  factory AnakRingkasModel.fromJson(Map<String, dynamic> json) {
    return AnakRingkasModel(
      id: int.tryParse('${json['id']}') ?? 0,
      nama: (json['nama'] ?? '-').toString(),
      nik: (json['nik'] ?? '-').toString(),
      usiaLabel: (json['usia_label'] ?? '- Bulan').toString(),
      jenisKelaminLabel: (json['jenis_kelamin_label'] ?? 'Laki-laki').toString(),
      infoPosyandu: (json['info_posyandu'] ?? 'Posyandu Terpadu • Data tersinkronisasi KMS').toString(),
      fotoProfil: (json['foto_profil_url'] ?? json['foto_profil'])?.toString(),
    );
  }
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

  factory MetrikModel.fromJson(Map<String, dynamic> json) {
    return MetrikModel(
      nilai: double.tryParse('${json['nilai']}') ?? 0.0,
      digits: int.tryParse('${json['digits']}') ?? 1,
      unit: (json['unit'] ?? '').toString(),
      footerLabel: (json['footer_label'] ?? '').toString(),
      footerNilai: (json['footer_nilai'] ?? '').toString(),
      badge: (json['badge'] ?? '').toString(),
      level: (json['level'] ?? 'ok').toString(),
      ringkas: (json['ringkas'] ?? '').toString(),
    );
  }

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

  factory PemeriksaanModel.fromJson(Map<String, dynamic> json) {
    return PemeriksaanModel(
      usiaBulan: int.tryParse('${json['usia_bulan']}') ?? 0,
      judul: (json['judul'] ?? 'Pemeriksaan').toString(),
      tanggalLokasi: (json['tanggal_lokasi'] ?? '-').toString(),
      verifikator: (json['verifikator'] ?? 'Bidan Posyandu').toString(),
      terbaru: json['terbaru'] == true || '${json['terbaru']}' == '1',
      tb: json['tb'] is Map<String, dynamic>
          ? MetrikModel.fromJson(json['tb'])
          : const MetrikModel(
              nilai: 0.0,
              unit: 'cm',
              footerLabel: 'Z-Score TB/U',
              footerNilai: '-',
              badge: 'Normal',
              level: 'ok',
              ringkas: '-',
            ),
      bb: json['bb'] is Map<String, dynamic>
          ? MetrikModel.fromJson(json['bb'])
          : const MetrikModel(
              nilai: 0.0,
              digits: 2,
              unit: 'kg',
              footerLabel: 'Status BB',
              footerNilai: 'Normal',
              badge: 'Gizi Baik / Normal',
              level: 'ok',
              ringkas: 'Normal',
            ),
      lila: json['lila'] is Map<String, dynamic>
          ? MetrikModel.fromJson(json['lila'])
          : const MetrikModel(
              nilai: 0.0,
              unit: 'cm',
              footerLabel: 'Status LiLA',
              footerNilai: 'Normal',
              badge: 'Normal',
              level: 'ok',
              ringkas: 'Normal',
            ),
      lk: json['lk'] is Map<String, dynamic>
          ? MetrikModel.fromJson(json['lk'])
          : const MetrikModel(
              nilai: 0.0,
              unit: 'cm',
              footerLabel: 'Klasifikasi',
              footerNilai: 'Ideal',
              badge: 'Normosefali',
              level: 'ok',
              ringkas: 'Normal',
            ),
    );
  }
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

  factory ImunisasiModel.fromJson(Map<String, dynamic> json) {
    final jenisStr = (json['jenis'] ?? 'vaksin').toString().toLowerCase();
    JenisImunisasi jenisEnum = JenisImunisasi.vaksin;
    if (jenisStr.contains('vitamin')) {
      jenisEnum = JenisImunisasi.vitamin;
    } else if (jenisStr.contains('obat')) {
      jenisEnum = JenisImunisasi.obat;
    } else if (jenisStr.contains('polio')) {
      jenisEnum = JenisImunisasi.polio;
    } else if (jenisStr.contains('bcg')) {
      jenisEnum = JenisImunisasi.bcg;
    }

    return ImunisasiModel(
      nama: (json['nama'] ?? '-').toString(),
      keterangan: (json['keterangan'] ?? '-').toString(),
      status: (json['status'] ?? 'Diberikan').toString(),
      jenis: jenisEnum,
      tanggal: (json['tanggal'] ?? '-').toString(),
      usiaLabel: (json['usia_label'] ?? '-').toString(),
      petugas: (json['petugas'] ?? 'Kader Posyandu').toString(),
      jabatan: (json['jabatan'] ?? 'Kader Posyandu').toString(),
    );
  }
}

class RiwayatPaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  const RiwayatPaginationMeta({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 10,
    this.total = 0,
    this.from = 0,
    this.to = 0,
  });

  bool get hasMultiplePages => lastPage > 1;

  factory RiwayatPaginationMeta.fromJson(
    Map<String, dynamic>? json, {
    required int fallbackCount,
    int fallbackPerPage = 10,
  }) {
    if (json == null) {
      return RiwayatPaginationMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: fallbackPerPage,
        total: fallbackCount,
        from: fallbackCount > 0 ? 1 : 0,
        to: fallbackCount,
      );
    }

    final currentPage = (int.tryParse('${json['current_page']}') ?? 1).clamp(1, 999999);
    final lastPage = (int.tryParse('${json['last_page']}') ?? 1).clamp(1, 999999);
    final perPage = (int.tryParse('${json['per_page']}') ?? fallbackPerPage).clamp(1, 50);
    final total = int.tryParse('${json['total']}') ?? fallbackCount;
    final parsedFrom = int.tryParse('${json['from']}');
    final parsedTo = int.tryParse('${json['to']}');
    final computedFrom = fallbackCount > 0 ? ((currentPage - 1) * perPage) + 1 : 0;
    final computedTo = fallbackCount > 0 ? computedFrom + fallbackCount - 1 : 0;

    return RiwayatPaginationMeta(
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
      from: parsedFrom ?? computedFrom,
      to: parsedTo ?? computedTo,
    );
  }
}

class RiwayatDashboardModel {
  final String posyanduNama;
  final int notifCount;
  final String statusPendampingan;
  final AnakRingkasModel? anakAktif;
  final List<AnakRingkasModel> daftarAnak;
  final List<PemeriksaanModel> pengukuran;
  final RiwayatPaginationMeta pengukuranMeta;
  final List<ImunisasiModel> imunisasi;
  final RiwayatPaginationMeta imunisasiMeta;
  final String diperbaruiLabel;

  const RiwayatDashboardModel({
    required this.posyanduNama,
    required this.notifCount,
    required this.statusPendampingan,
    this.anakAktif,
    required this.daftarAnak,
    required this.pengukuran,
    this.pengukuranMeta = const RiwayatPaginationMeta(),
    required this.imunisasi,
    this.imunisasiMeta = const RiwayatPaginationMeta(),
    required this.diperbaruiLabel,
  });

  factory RiwayatDashboardModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawAnakAktif = data['anak_aktif'] is Map<String, dynamic>
        ? data['anak_aktif'] as Map<String, dynamic>
        : null;

    final rawDaftarAnak = data['daftar_anak'] is List
        ? data['daftar_anak'] as List<dynamic>
        : [];

    final rawPengukuran = data['pengukuran'] is List
        ? data['pengukuran'] as List<dynamic>
        : [];

    final rawImunisasi = data['imunisasi'] is List
        ? data['imunisasi'] as List<dynamic>
        : [];

    final daftarAnak = rawDaftarAnak
        .whereType<Map<String, dynamic>>()
        .map(AnakRingkasModel.fromJson)
        .toList();

    final AnakRingkasModel? parsedAnakAktif =
        (rawAnakAktif != null && rawAnakAktif.isNotEmpty)
            ? AnakRingkasModel.fromJson(rawAnakAktif)
            : (daftarAnak.isNotEmpty ? daftarAnak.first : null);

    final pengukuran = rawPengukuran
        .whereType<Map<String, dynamic>>()
        .map(PemeriksaanModel.fromJson)
        .toList();

    final imunisasi = rawImunisasi
        .whereType<Map<String, dynamic>>()
        .map(ImunisasiModel.fromJson)
        .toList();

    final pengukuranMeta = RiwayatPaginationMeta.fromJson(
      data['pengukuran_meta'] is Map<String, dynamic>
          ? data['pengukuran_meta'] as Map<String, dynamic>
          : null,
      fallbackCount: pengukuran.length,
    );

    final imunisasiMeta = RiwayatPaginationMeta.fromJson(
      data['imunisasi_meta'] is Map<String, dynamic>
          ? data['imunisasi_meta'] as Map<String, dynamic>
          : null,
      fallbackCount: imunisasi.length,
    );

    return RiwayatDashboardModel(
      posyanduNama:
          (data['posyandu_nama'] ?? 'Posyandu Terpadu Prevanta').toString(),
      notifCount: int.tryParse('${data['notif_count'] ?? 0}') ?? 0,
      statusPendampingan: (data['status_pendampingan'] ?? 'Normal').toString(),
      anakAktif: parsedAnakAktif,
      daftarAnak: daftarAnak,
      pengukuran: pengukuran,
      pengukuranMeta: pengukuranMeta,
      imunisasi: imunisasi,
      imunisasiMeta: imunisasiMeta,
      diperbaruiLabel: (data['diperbarui_label'] ?? '-').toString(),
    );
  }
}
