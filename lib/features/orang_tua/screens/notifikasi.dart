// File: lib/features/orang_tua/screens/notifikasi.dart
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import '../service/notifikasi_service.dart';
import '../widgets/anakku_widgets.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

enum _TabFilter { semua, mendatang, hariIni, lewat }

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final NotifikasiService _service = NotifikasiService();

  bool _isLoading = true;
  bool _hasError = false;
  NotifikasiResponse? _data;
  _TabFilter _tab = _TabFilter.semua;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await _service.getJadwalNotifikasi();
    if (!mounted) return;
    setState(() {
      _data = result;
      _isLoading = false;
      _hasError = result == null;
    });
  }

  List<JadwalNotifModel> get _filtered {
    if (_data == null) return [];
    switch (_tab) {
      case _TabFilter.mendatang:
        return _data!.mendatang;
      case _TabFilter.hariIni:
        return _data!.hariIni;
      case _TabFilter.lewat:
        return _data!.lewat;
      case _TabFilter.semua:
        return _data!.semua;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnakkuColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withOpacity(0.06),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AnakkuColors.textDark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AnakkuColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.primaryDark,
            ),
            tooltip: 'Perbarui',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Deskripsi singkat
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: const Text(
              'Kunjungi posyandu sesuai jadwal untuk memantau tumbuh kembang balita.',
              style: TextStyle(
                fontSize: 12,
                color: AnakkuColors.textMuted,
                height: 1.4,
              ),
            ),
          ),

          // Filter Tabs
          _buildFilterTabs(),

          // Konten
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryDark,
                    ),
                  )
                : _hasError
                    ? _buildErrorState()
                    : _filtered.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: AppColors.primaryDark,
                            onRefresh: _load,
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 32),
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  _buildJadwalCard(_filtered[i]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      {'label': 'Semua', 'tab': _TabFilter.semua},
      {'label': 'Mendatang', 'tab': _TabFilter.mendatang},
      {'label': 'Hari Ini', 'tab': _TabFilter.hariIni},
      {'label': 'Sudah Lewat', 'tab': _TabFilter.lewat},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((tab) {
            final t = tab['tab'] as _TabFilter;
            final isSelected = _tab == t;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => setState(() => _tab = t),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AnakkuColors.background,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AnakkuColors.divider,
                    ),
                  ),
                  child: Text(
                    tab['label'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : AnakkuColors.textMuted,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildJadwalCard(JadwalNotifModel item) {
    // Tentukan warna & ikon berdasarkan status waktu
    final Color iconColor;
    final Color iconBg;
    final IconData iconData;
    final Color borderColor;

    if (item.isHariIni) {
      iconColor = const Color(0xFF16A34A);
      iconBg = const Color(0xFFDCFCE7);
      iconData = Icons.today_rounded;
      borderColor = const Color(0xFF86EFAC);
    } else if (item.isMendatang) {
      iconColor = AppColors.primaryDark;
      iconBg = const Color(0xFFFDE8E8);
      iconData = Icons.event_available_rounded;
      borderColor = AnakkuColors.primaryBorder;
    } else {
      iconColor = AnakkuColors.textMuted;
      iconBg = const Color(0xFFF1F5F9);
      iconData = Icons.event_note_rounded;
      borderColor = AnakkuColors.divider;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ikon status
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),

          // Konten
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul kegiatan
                Text(
                  item.jenisKegiatan,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AnakkuColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),

                // Tanggal lengkap
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 13,
                      color: AnakkuColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.tanggalLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AnakkuColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),

                // Lokasi (jika ada)
                if (item.lokasi != null && item.lokasi!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: AnakkuColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.lokasi!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AnakkuColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Keterangan (jika ada)
                if (item.keterangan != null && item.keterangan!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    item.keterangan!,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AnakkuColors.textMuted,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 8),

                // Badge waktu relatif
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.waktuLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: iconColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        const SizedBox(height: 60),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AnakkuColors.divider),
                ),
                child: const Icon(
                  Icons.event_busy_outlined,
                  size: 32,
                  color: AnakkuColors.textHint,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Belum ada jadwal',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AnakkuColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Jadwal posyandu yang ditambahkan Kader\nakan muncul di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 44,
            color: AnakkuColors.textHint,
          ),
          const SizedBox(height: 12),
          const Text(
            'Gagal memuat jadwal',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AnakkuColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Periksa koneksi internet & pastikan\nserver Laravel aktif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AnakkuColors.textMuted),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
