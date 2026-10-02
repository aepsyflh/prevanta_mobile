import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Halaman Tambah Balita — konversi dari create.blade.php
///
/// Tampilan statis dengan TextFormField dan validasi.
/// Belum terhubung API. Data orang tua menggunakan dummy.
class TambahBalitaScreen extends StatefulWidget {
  const TambahBalitaScreen({super.key});

  @override
  State<TambahBalitaScreen> createState() => _TambahBalitaScreenState();
}

class _TambahBalitaScreenState extends State<TambahBalitaScreen> {
  // ============================================================
  // FORM KEY & CONTROLLERS
  // ============================================================
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _alamatController = TextEditingController();
  final _ortuSearchController = TextEditingController();
  final _tanggalLahirController = TextEditingController();

  // ============================================================
  // STATE
  // ============================================================
  String? _selectedGender; // 'L' atau 'P'
  DateTime? _selectedDate;
  bool _sameAddress = false;

  // Orang tua terpilih (statis/dummy)
  Map<String, String>? _selectedOrtu;
  bool _showOrtuDropdown = false;

  // Data dummy orang tua (nanti diganti dari API)
  final List<Map<String, String>> _dummyOrtuList = [
    {
      'id': '1',
      'nama': 'Ny. Siti Aminah',
      'alamat': 'RT 04 / RW 02 Dusun Melati, Desa Sukamaju',
      'telepon': '0812-8899-2311',
    },
    {
      'id': '2',
      'nama': 'Ny. Dewi Lestari',
      'alamat': 'RT 01 / RW 03 Dusun Anggrek, Desa Sukamaju',
      'telepon': '0856-1234-5678',
    },
    {
      'id': '3',
      'nama': 'Tn. Ahmad Naufal',
      'alamat': 'RT 02 / RW 01 Dusun Mawar, Desa Sukamaju',
      'telepon': '0878-9012-3456',
    },
  ];

  List<Map<String, String>> _filteredOrtuList = [];

  @override
  void initState() {
    super.initState();
    _filteredOrtuList = _dummyOrtuList;

    _ortuSearchController.addListener(_filterOrtu);
    _nikController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _alamatController.dispose();
    _ortuSearchController.dispose();
    _tanggalLahirController.dispose();
    super.dispose();
  }

  // ============================================================
  // METHODS
  // ============================================================

  /// Filter daftar orang tua berdasarkan keyword pencarian.
  void _filterOrtu() {
    final query = _ortuSearchController.text.toLowerCase();
    setState(() {
      _filteredOrtuList = _dummyOrtuList
          .where((o) => o['nama']!.toLowerCase().contains(query))
          .toList();
    });
  }

  /// Pilih orang tua dari dropdown.
  void _selectOrtu(Map<String, String> ortu) {
    setState(() {
      _selectedOrtu = ortu;
      _showOrtuDropdown = false;
      _ortuSearchController.clear();

      // Jika checkbox "sama alamat" aktif, isi alamat otomatis
      if (_sameAddress) {
        _alamatController.text = ortu['alamat'] ?? '';
      }
    });
  }

  /// Ganti / batalkan pilihan orang tua.
  void _resetOrtu() {
    setState(() {
      _selectedOrtu = null;
      _showOrtuDropdown = true;
    });
  }

  /// Buka date picker untuk tanggal lahir.
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 6), // Balita max 5 tahun
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: const Color(0xFF8B1A1A),
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  /// Hitung usia dalam bulan dari tanggal lahir.
  String _hitungUsia() {
    if (_selectedDate == null) return '-';
    final now = DateTime.now();
    int bulan = (now.year - _selectedDate!.year) * 12 +
        (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;
    if (bulan < 0) bulan = 0;
    return '$bulan Bulan';
  }

  /// Tentukan kategori usia posyandu.
  String _kategoriaUsia() {
    if (_selectedDate == null) return '-';
    final now = DateTime.now();
    int bulan = (now.year - _selectedDate!.year) * 12 +
        (now.month - _selectedDate!.month);
    if (now.day < _selectedDate!.day) bulan--;

    if (bulan < 0) return '-';
    if (bulan <= 24) return 'Baduta (Bawah Dua Tahun)';
    if (bulan <= 60) return 'Balita (Bawah Lima Tahun)';
    return 'Di atas usia balita';
  }

  /// Handler tombol Simpan
  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      // Validasi tambahan: orang tua harus dipilih
      if (_selectedOrtu == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih orang tua terlebih dahulu'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validasi tambahan: jenis kelamin harus dipilih
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih jenis kelamin'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // TODO: Kirim data ke API via BalitaService
      // Untuk sekarang, tampilkan pesan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data balita berhasil disimpan! (demo)'),
          backgroundColor: Color(0xFF0D7A5F),
        ),
      );

      Navigator.pop(context);
    }
  }

  // ============================================================
  // BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- AppBar ---
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Daftar Balita'),
        actions: [
          // Chip Posyandu
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0D7A5F).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_hospital, size: 12, color: Color(0xFF0D7A5F)),
                SizedBox(width: 4),
                Text(
                  'Posyandu Mawar',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF0D7A5F),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // --- Body ---
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ============================
              // HEADER FORMULIR
              // ============================
              _buildFormHeader(),
              const SizedBox(height: 20),

              // ============================
              // FIELD: NAMA BALITA
              // ============================
              _buildSectionCard(
                children: [
                  _buildFieldLabel('NAMA LENGKAP BALITA', isRequired: true),
                  const SizedBox(height: 4),
                  _buildFieldHintTop('Sesuai Dokumen Resmi'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _namaController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Muhammad Rayyan Al-Ghifari',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama balita wajib diisi';
                      }
                      if (value.trim().length < 3) {
                        return 'Nama minimal 3 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  _buildHintRow(
                    'Nama sesuai dengan akta kelahiran atau KK.',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ============================
              // FIELD: NIK BALITA
              // ============================
              _buildSectionCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFieldLabel('NIK BALITA', isRequired: true),
                      Text(
                        '${_nikController.text.length}/16 digit',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nikController,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Masukkan 16 digit NIK balita',
                      counterText: '', // Sembunyikan counter bawaan
                      prefixIcon: Icon(Icons.credit_card_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'NIK wajib diisi';
                      }
                      if (value.length != 16) {
                        return 'NIK harus 16 digit';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  _buildHintRow(
                    'Bila belum memiliki NIK, gunakan NIK Kepala Keluarga sementara.',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ============================
              // FIELD: PILIH ORANG TUA
              // ============================
              _buildSectionCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFieldLabel('PILIH ORANG TUA', isRequired: true),
                      GestureDetector(
                        onTap: () {
                          // TODO: Navigasi ke halaman daftarkan orang tua baru
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.person_add_alt_1,
                                size: 14, color: Color(0xFF8B1A1A)),
                            SizedBox(width: 4),
                            Text(
                              'Daftarkan Baru',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8B1A1A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Search Box
                  if (_selectedOrtu == null) ...[
                    TextFormField(
                      controller: _ortuSearchController,
                      decoration: InputDecoration(
                        hintText: 'Cari nama orang tua...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _ortuSearchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _ortuSearchController.clear();
                                },
                              )
                            : null,
                      ),
                      onTap: () {
                        setState(() => _showOrtuDropdown = true);
                      },
                    ),
                    const SizedBox(height: 8),

                    // Dropdown List Orang Tua
                    if (_showOrtuDropdown)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 180),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE8E8E8)),
                        ),
                        child: _filteredOrtuList.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Tidak ditemukan',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: _filteredOrtuList.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final ortu = _filteredOrtuList[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: const Color(0xFF8B1A1A)
                                          .withValues(alpha: 0.1),
                                      child: Text(
                                        ortu['nama']![0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFF8B1A1A),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      ortu['nama']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    onTap: () => _selectOrtu(ortu),
                                  );
                                },
                              ),
                      ),
                  ],

                  // Kartu Orang Tua Terpilih
                  if (_selectedOrtu != null) _buildSelectedOrtuCard(),
                ],
              ),
              const SizedBox(height: 12),

              // ============================
              // FIELD: TANGGAL LAHIR + USIA
              // ============================
              _buildSectionCard(
                children: [
                  _buildFieldLabel('TANGGAL LAHIR', isRequired: true),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _tanggalLahirController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'Pilih tanggal lahir',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    onTap: _pickDate,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Tanggal lahir wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  _buildHintRow(
                    'Pilih tanggal lahir sesuai surat keterangan lahir/akta.',
                  ),
                  const SizedBox(height: 14),

                  // Kalkulator Usia
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KALKULATOR USIA POSYANDU',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF555555),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.cake_outlined,
                                size: 16, color: Color(0xFF8B1A1A)),
                            const SizedBox(width: 6),
                            Text(
                              'Usia: ${_hitungUsia()}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            if (_selectedDate != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF8B1A1A).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _kategoriaUsia(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF8B1A1A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _buildHintRow(
                          'Digunakan sebagai parameter acuan grafik Z-Score KMS.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ============================
              // FIELD: JENIS KELAMIN
              // ============================
              _buildSectionCard(
                children: [
                  _buildFieldLabel('JENIS KELAMIN', isRequired: true),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Laki-laki
                      Expanded(
                        child: _GenderButton(
                          icon: Icons.male_rounded,
                          label: 'Laki-laki',
                          isSelected: _selectedGender == 'L',
                          onTap: () =>
                              setState(() => _selectedGender = 'L'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Perempuan
                      Expanded(
                        child: _GenderButton(
                          icon: Icons.female_rounded,
                          label: 'Perempuan',
                          isSelected: _selectedGender == 'P',
                          onTap: () =>
                              setState(() => _selectedGender = 'P'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ============================
              // FIELD: ALAMAT DOMISILI
              // ============================
              _buildSectionCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFieldLabel('ALAMAT DOMISILI', isRequired: true),
                      // Checkbox sama dengan orang tua
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _sameAddress = !_sameAddress;
                            if (_sameAddress && _selectedOrtu != null) {
                              _alamatController.text =
                                  _selectedOrtu!['alamat'] ?? '';
                            }
                          });
                        },
                        child: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _sameAddress,
                                onChanged: (val) {
                                  setState(() {
                                    _sameAddress = val ?? false;
                                    if (_sameAddress &&
                                        _selectedOrtu != null) {
                                      _alamatController.text =
                                          _selectedOrtu!['alamat'] ?? '';
                                    }
                                  });
                                },
                                activeColor: const Color(0xFF8B1A1A),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Sama Orang Tua',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _alamatController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Alamat lengkap tempat tinggal',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Alamat wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  _buildHintRow(
                    'Pastikan RW/RT dicantumkan dengan jelas untuk penugasan kunjungan kader.',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ============================
              // TOMBOL AKSI
              // ============================
              Row(
                children: [
                  // Batal
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Simpan
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _handleSubmit,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Simpan Balita'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HELPER WIDGETS
  // ============================================================

  /// Header formulir dengan ikon dan deskripsi.
  Widget _buildFormHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E8E8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF8B1A1A).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.child_care,
              color: Color(0xFF8B1A1A),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Formulir Balita Baru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Lengkapi identitas anak akurat untuk integrasi KMS digital dan pemantauan gizi Posyandu.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF777777),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Card pembungkus section form.
  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0EDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  /// Label field dengan tanda wajib (*).
  Widget _buildFieldLabel(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF444444),
            letterSpacing: 0.8,
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B1A1A),
            ),
          ),
      ],
    );
  }

  /// Hint atas field (contoh: "Sesuai Dokumen Resmi").
  Widget _buildFieldHintTop(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade500,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  /// Baris hint di bawah field dengan ikon tanda tanya.
  Widget _buildHintRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.help_outline, size: 13, color: Colors.grey.shade400),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  /// Kartu orang tua yang sudah dipilih.
  Widget _buildSelectedOrtuCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8DDD8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor:
                    const Color(0xFF8B1A1A).withValues(alpha: 0.12),
                child: Text(
                  _selectedOrtu!['nama']![0].toUpperCase() +
                      (_selectedOrtu!['nama']!.split(' ').length > 1
                          ? _selectedOrtu!['nama']!.split(' ')[1][0]
                              .toUpperCase()
                          : ''),
                  style: const TextStyle(
                    color: Color(0xFF8B1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _selectedOrtu!['nama']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D7A5F).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle,
                                  size: 11, color: Color(0xFF0D7A5F)),
                              SizedBox(width: 3),
                              Text(
                                'Terpilih',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF0D7A5F),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Tombol Ganti
              TextButton.icon(
                onPressed: _resetOrtu,
                icon: const Icon(Icons.swap_horiz, size: 14),
                label: const Text('Ganti', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF8B1A1A),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Alamat & Telepon
          Row(
            children: [
              Icon(Icons.location_on_outlined,
                  size: 13, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  _selectedOrtu!['alamat'] ?? '-',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.phone_outlined,
                  size: 13, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                _selectedOrtu!['telepon'] ?? '-',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================================================================
// WIDGET: Gender Toggle Button
// ================================================================

/// Tombol toggle untuk pemilihan jenis kelamin.
class _GenderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF8B1A1A)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF8B1A1A)
                : const Color(0xFFDDDDDD),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : const Color(0xFF777777),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF777777),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
