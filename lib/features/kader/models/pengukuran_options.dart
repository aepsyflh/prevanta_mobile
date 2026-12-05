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
  final String? tanggalMinimal;
  final String? tanggalMaksimal;
  final Set<String> bulanTercatat;

  /// Membuat kumpulan opsi yang diperlukan oleh halaman catat pengukuran.
  const PengukuranOptions({
    required this.imunisasi,
    required this.vitamin,
    required this.batas,
    required this.sudahDiukurBulanIni,
    required this.tanggalPengukuran,
    this.tanggalMinimal,
    this.tanggalMaksimal,
    this.bulanTercatat = const {},
  });

  /// Memeriksa apakah bulan dari [date] sudah memiliki catatan pengukuran balita.
  bool isMonthRecorded(DateTime date) {
    final monthKey =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
    if (bulanTercatat.isNotEmpty) {
      return bulanTercatat.contains(monthKey);
    }
    if (!sudahDiukurBulanIni) {
      return false;
    }
    final defaultDate = DateTime.tryParse(tanggalPengukuran);
    if (defaultDate == null) {
      return true;
    }
    return date.year == defaultDate.year && date.month == defaultDate.month;
  }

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

    final rawMonths = (json['bulan_tercatat'] as List? ?? const [])
        .map((item) => '$item'.trim())
        .where((item) => item.isNotEmpty)
        .toSet();

    final rawMinDate = json['tanggal_minimal']?.toString().trim();
    final rawMaxDate = json['tanggal_maksimal']?.toString().trim();

    return PengukuranOptions(
      imunisasi: parseOptions('imunisasi', 'nama_imunisasi'),
      vitamin: parseOptions('vitamin', 'nama_vitamin'),
      batas: limits,
      sudahDiukurBulanIni: json['sudah_diukur_bulan_ini'] == true,
      tanggalPengukuran: '${json['tanggal_pengukuran'] ?? ''}',
      tanggalMinimal:
          (rawMinDate != null && rawMinDate.isNotEmpty) ? rawMinDate : null,
      tanggalMaksimal:
          (rawMaxDate != null && rawMaxDate.isNotEmpty) ? rawMaxDate : null,
      bulanTercatat: rawMonths,
    );
  }
}
