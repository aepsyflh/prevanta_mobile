class PengukuranOption {
  final int id;
  final String nama;

  const PengukuranOption({required this.id, required this.nama});

  factory PengukuranOption.fromJson(
    Map<String, dynamic> json,
    String nameKey,
  ) => PengukuranOption(
    id: int.tryParse('${json['id']}') ?? 0,
    nama: '${json[nameKey] ?? '-'}',
  );
}

class PengukuranOptions {
  final List<PengukuranOption> imunisasi;
  final List<PengukuranOption> vitamin;
  final Map<String, ({double min, double max})> batas;
  final bool sudahDiukurBulanIni;
  final String tanggalPengukuran;

  const PengukuranOptions({
    required this.imunisasi,
    required this.vitamin,
    required this.batas,
    required this.sudahDiukurBulanIni,
    required this.tanggalPengukuran,
  });

  factory PengukuranOptions.fromJson(Map<String, dynamic> json) {
    List<PengukuranOption> parseOptions(String key, String nameKey) =>
        (json[key] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((item) => PengukuranOption.fromJson(item, nameKey))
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
