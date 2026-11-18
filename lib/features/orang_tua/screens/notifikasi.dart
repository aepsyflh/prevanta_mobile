// File: lib/features/orang_tua/screens/notifikasi.dart
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import '../widgets/anakku_widgets.dart';

enum NotifCategory { semua, jadwal, pengukuran, imunisasi }

class NotifikasiItem {
  final String id;
  final String judul;
  final String pesan;
  final String waktu;
  final NotifCategory category;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  bool isRead;

  NotifikasiItem({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.isRead = false,
  });
}

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  NotifCategory _selectedCategory = NotifCategory.semua;

  // Daftar notifikasi default / dinamis
  late List<NotifikasiItem> _notifList;

  @override
  void initState() {
    super.initState();
    _notifList = [
      NotifikasiItem(
        id: '1',
        judul: 'Hasil Pengukuran Terverifikasi',
        pesan:
            'Pengukuran antropometri balita telah diverifikasi oleh Bidan Desa. Status gizi dan pertumbuhan dinyatakan Normal.',
        waktu: '1 jam yang lalu',
        category: NotifCategory.pengukuran,
        icon: Icons.verified_rounded,
        iconColor: const Color(0xFF16A34A),
        iconBgColor: const Color(0xFFDCFCE7),
        isRead: false,
      ),
      NotifikasiItem(
        id: '2',
        judul: 'Jadwal Posyandu Rutin',
        pesan:
            'Kegiatan Posyandu Rutin & Penimbangan Balita akan diselenggarakan hari Senin di Balai Posyandu Terpadu pukul 08.00 WIB.',
        waktu: 'Hari ini, 08:30',
        category: NotifCategory.jadwal,
        icon: Icons.event_available_rounded,
        iconColor: AppColors.primaryDark,
        iconBgColor: const Color(0xFFFDE8E8),
        isRead: false,
      ),
      NotifikasiItem(
        id: '3',
        judul: 'Pemberian Kapsul Vitamin A & Imunisasi',
        pesan:
            'Jadwal pemberian kapsul Vitamin A dan imunisasi lanjutan balita telah dibuka. Mohon membawa buku KIA / KMS.',
        waktu: 'Kemarin, 14:15',
        category: NotifCategory.imunisasi,
        icon: Icons.medication_rounded,
        iconColor: const Color(0xFFD97706),
        iconBgColor: const Color(0xFFFEF3C7),
        isRead: false,
      ),
      NotifikasiItem(
        id: '4',
        judul: 'Edukasi: Tips Nutrisi Cegah Stunting',
        pesan:
            'Artikel panduan baru seputar pemenuhan gizi protein hewani harian untuk optimalisasi tumbuh kembang anak telah tersedia.',
        waktu: '3 hari yang lalu',
        category: NotifCategory.semua,
        icon: Icons.menu_book_rounded,
        iconColor: const Color(0xFF2563EB),
        iconBgColor: const Color(0xFFDBEAFE),
        isRead: true,
      ),
    ];
  }

  int get _unreadCount => _notifList.where((n) => !n.isRead).length;

  List<NotifikasiItem> get _filteredList {
    if (_selectedCategory == NotifCategory.semua) return _notifList;
    return _notifList.where((n) => n.category == _selectedCategory).toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (var item in _notifList) {
        item.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi telah ditandai sudah dibaca.'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleRead(NotifikasiItem item) {
    setState(() {
      item.isRead = !item.isRead;
    });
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
          'Pemberitahuan & Notifikasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AnakkuColors.textDark,
          ),
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Tandai Dibaca',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          _buildFilterTabs(),

          // List Notifikasi
          Expanded(
            child: _filteredList.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: _filteredList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _filteredList[index];
                      return _buildNotifCard(item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      {'label': 'Semua', 'category': NotifCategory.semua},
      {'label': 'Jadwal', 'category': NotifCategory.jadwal},
      {'label': 'Pengukuran', 'category': NotifCategory.pengukuran},
      {'label': 'Imunisasi', 'category': NotifCategory.imunisasi},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((tab) {
            final cat = tab['category'] as NotifCategory;
            final isSelected = _selectedCategory == cat;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => setState(() => _selectedCategory = cat),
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

  Widget _buildNotifCard(NotifikasiItem item) {
    return InkWell(
      onTap: () => _toggleRead(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFFFF9FA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead
                ? AnakkuColors.divider
                : AnakkuColors.primaryBorder.withOpacity(0.6),
            width: item.isRead ? 1.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon Notifikasi
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                size: 20,
                color: item.iconColor,
              ),
            ),
            const SizedBox(width: 12),

            // Konten Teks
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.judul,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: AnakkuColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.pesan,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AnakkuColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.waktu,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: item.isRead
                          ? AnakkuColors.textHint
                          : AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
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
              Icons.notifications_off_outlined,
              size: 32,
              color: AnakkuColors.textHint,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada notifikasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AnakkuColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pemberitahuan terbaru seputar posyandu akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AnakkuColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
