/// Menyimpan satu pilihan imunisasi atau vitamin dari server.
class PengukuranOption {
  final int id;
  final String nama;

  /// Membuat pilihan layanan dengan ID dan label yang siap ditampilkan.
  const PengukuranOption({required this.id, required this.nama});

  /// Membaca ID dan label pilihan layanan dari respons API.
  factory PengukuranOption.fromJson(
    Map<String, dynamic> json,
    String nameKey,
  ) => PengukuranOption(
    id: int.tryParse('${json['id']}') ?? 0,
    nama: '${json[nameKey] ?? '-'}',
  );
}

/// Menyimpan opsi formulir, batas antropometri, dan status pengukuran bulanan.
class PengukuranOptions {
  final List<PengukuranOption> imunisasi;
  final List<PengukuranOption> vitamin;
  final Map<String, ({double min, double max})> batas;
  final bool sudahDiukurBulanIni;
  final String tanggalPengukuran;

  /// Membuat kumpulan opsi yang diperlukan oleh halaman catat pengukuran.
  const PengukuranOptions({
    required this.imunisasi,
    required this.vitamin,
    required this.batas,
    required this.sudahDiukurBulanIni,
    required this.tanggalPengukuran,
  });

  /// Memetakan opsi layanan dan batas nilai dari respons server.
  factory PengukuranOptions.fromJson(Map<String, dynamic> json) {
    /// Membaca satu daftar opsi dari kunci JSON dan nama labelnya.
    List<PengukuranOption> parseOptions(String key, String nameKey) =>
        (json[key] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((item) {
              // Ubah setiap objek layanan menjadi pilihan berlabel.
              return PengukuranOption.fromJson(item, nameKey);
            })
            .toList();

    final rawLimits = json['batas'] as Map<String, dynamic>? ?? const {};
    final limits = <String, ({double min, double max})>{};
    for (final entry in rawLimits.entries) {
      if (entry.value is Map<String, dynamic>) {
        final range = entry.value as Map<String, dynamic>;
        limits[entry.key] = (
          min: double.tryParse('${range['min']}') ?? 0,
          max: double.tryParse('${range['max']}') ?? 0,
        );
      }
    }

    return PengukuranOptions(
      imunisasi: parseOptions('imunisasi', 'nama_imunisasi'),
      vitamin: parseOptions('vitamin', 'nama_vitamin'),
      batas: limits,
      sudahDiukurBulanIni: json['sudah_diukur_bulan_ini'] == true,
      tanggalPengukuran: '${json['tanggal_pengukuran'] ?? ''}',
    );
  }
}
