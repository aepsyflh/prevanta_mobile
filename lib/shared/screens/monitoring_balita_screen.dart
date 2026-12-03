import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/file_download_helper.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/kader/screens/edit_balita.dart';
import 'package:prevanta_mobile/features/kader/service/monitoring_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

/// Halaman Monitoring Balita reusable untuk role Kader maupun Bidan.
///
/// Layout identik untuk kedua role; khusus role `'kader'` menampilkan
/// tombol `+ Tambah Balita` dan aksi edit pada kartu balita.
/// Layar daftar balita bersama untuk monitoring Kader dan Bidan.
class SharedMonitoringBalitaScreen extends StatefulWidget {
  final String role; // 'kader' | 'bidan'
  final bool isNestedInMainNav;

  /// Menyimpan role agar layar dapat menyesuaikan fitur yang ditampilkan.
  const SharedMonitoringBalitaScreen({
    super.key,
    required this.role,
    this.isNestedInMainNav = false,
  });

  /// Membuat state yang mengelola data, filter, dan pagination monitoring.
  @override
  State<SharedMonitoringBalitaScreen> createState() =>
      _SharedMonitoringBalitaScreenState();
}

class _SharedMonitoringBalitaScreenState
    extends State<SharedMonitoringBalitaScreen> {
  final int _selectedNavIndex = 1;

  /// Menentukan apakah layar berjalan dalam mode Kader.
  bool get _isKader => widget.role.toLowerCase() == 'kader';

  // Filter state — semua filter dikirim ke server
  String _searchQuery = '';
  String _filterStatus = 'Semua'; // 'Semua' | 'normal' | 'warning' | 'danger'
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  // Pagination state
  final MonitoringService _service = MonitoringService();
  final List<BalitaMonitoringItem> _balitaList = [];
  MonitoringSummary _summary =
      const MonitoringSummary(total: 0, normal: 0, pendek: 0, sangatPendek: 0);
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;

  final ScrollController _scrollController = ScrollController();

  /// Memuat halaman pertama dan memasang listener untuk scroll bertahap.
  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
    _scrollController.addListener(_onScroll);
  }

  /// Membersihkan timer, controller pencarian, dan controller scroll.
  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Mengubah tab status UI menjadi nilai filter yang dipahami API.
  String? get _statusParam {
    switch (_filterStatus) {
      case 'normal':
        return 'normal';
      case 'warning':
        return 'pendek';
      case 'danger':
        return 'sangat_pendek';
      default:
        return null;
    }
  }

  /// Mengambil halaman balita; reset mengosongkan daftar dan mulai dari awal.
  Future<void> _loadPage({bool reset = false}) async {
    if (reset) {
      if (!mounted) return;
      setState(() {
        _isLoading = true;
        _hasError = false;
        _currentPage = 1;
        _balitaList.clear();
      });
    } else {
      if (_isLoadingMore || _currentPage >= _lastPage) return;
      setState(() => _isLoadingMore = true);
    }

    final page = reset ? 1 : _currentPage + 1;

    final result = await _service.getMonitoringBalita(
      page: page,
      perPage: 15,
      search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
      status: _statusParam,
      role: _isKader ? 'kader' : 'bidan',
    );

    if (!mounted) return;
    setState(() {
      if (reset) {
        _isLoading = false;
        _summary = result.summary;
        _balitaList.clear();
      } else {
        _isLoadingMore = false;
      }
      _balitaList.addAll(result.balita);
      _currentPage = result.meta.currentPage;
      _lastPage = result.meta.lastPage;
      _hasError = !result.success && result.balita.isEmpty;
    });
  }

  /// Meminta halaman berikutnya ketika posisi scroll mendekati bagian bawah.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    if (current >= maxScroll - 200 &&
        !_isLoadingMore &&
        _currentPage < _lastPage) {
      _loadPage();
    }
  }

  /// Menunda pencarian 500 ms agar API tidak dipanggil setiap ketikan.
  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchQuery != v) {
        _searchQuery = v;
        _loadPage(reset: true);
      }
    });
  }

  /// Mengubah filter status lalu memuat ulang daftar dari halaman pertama.
  void _onTabChanged(String key) {
    HapticFeedback.lightImpact();
    final newStatus = key == 'semua' ? 'Semua' : key;
    if (_filterStatus == newStatus) return;
    setState(() => _filterStatus = newStatus);
    _loadPage(reset: true);
  }

  /// Menyediakan label dan warna untuk chip filter status pertumbuhan.
  List<({String label, String key, Color color})> get _statusTabs => [
        (label: 'Semua', key: 'semua', color: AppColors.primaryDark),
        (label: 'Normal', key: 'normal', color: AppColors.green),
        (label: 'Pendek', key: 'warning', color: AppColors.amber),
        (label: 'Sangat Pendek', key: 'danger', color: AppColors.red),
      ];

  /// Menyusun layar monitoring, daftar kartu balita, dan aksi per role.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            child: Column(
              children: [
                const KaderHeader(horizontalPadding: 16),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _loadPage(reset: true),
                    color: AppColors.primaryDark,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        // ── HEADER ──
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTitleSection(),
                                const SizedBox(height: 14),

                                // ── Search Bar ──
                                Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                      width: 1.0,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x060F172A),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: _onSearchChanged,
                                    style: AppTextStyles.inputText.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.judulhalaman,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Cari nama balita atau 16 digit NIK...',
                                      hintStyle: AppTextStyles.inputHint
                                          .copyWith(color: AppColors.slate400),
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      suffixIcon: _searchQuery.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                _searchController.clear();
                                                _searchQuery = '';
                                                _loadPage(reset: true);
                                              },
                                              child: const Icon(
                                                Icons.cancel_rounded,
                                                size: 18,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 13,
                                        horizontal: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // ── Tab Filter Status ──
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  child: Row(
                                    children: _statusTabs.map((tab) {
                                      final isSelected =
                                          _filterStatus == tab.key ||
                                              (_filterStatus == 'Semua' &&
                                                  tab.key == 'semua');
                                      return GestureDetector(
                                        onTap: () => _onTabChanged(tab.key),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                              milliseconds: 200),
                                          curve: Curves.easeInOut,
                                          margin:
                                              const EdgeInsets.only(right: 8),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? tab.color
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: isSelected
                                                  ? tab.color
                                                  : const Color(0xFFE2E8F0),
                                              width: 1.0,
                                            ),
                                          ),
                                          child: Text(
                                            tab.label,
                                            style: AppTextStyles.button
                                                .copyWith(
                                              fontSize: 12.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              color: isSelected
                                                  ? Colors.white
                                                  : const Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // ── Header Daftar ──
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.people_alt_rounded,
                                          color: AppColors.primaryDark,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Daftar Balita',
                                          style: AppTextStyles.sectionHeader,
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                            color: const Color(0xFFE8EDEE)),
                                      ),
                                      child: Text(
                                        '${_summary.total} Balita',
                                        style: AppTextStyles.captionSemiBold
                                            .copyWith(
                                          fontSize: 11,
                                          color: AppColors.slate500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),

                        // ── BODY: Loading / Error / Empty / List ──
                        if (_isLoading)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          )
                        else if (_hasError)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 24),
                              child: Center(
                                child: Column(
                                  children: [
                                    const Icon(Icons.wifi_off_rounded,
                                        size: 40, color: AppColors.textMuted),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Gagal memuat data. Tarik untuk refresh.',
                                      style: AppTextStyles.bodyRegular
                                          .copyWith(
                                              color: AppColors.textMuted,
                                              fontSize: 13),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else if (_balitaList.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 24),
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 36),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Center(
                                  child: Column(
                                    children: [
                                      const Icon(Icons.search_off_rounded,
                                          size: 40,
                                          color: AppColors.textMuted),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tidak ada data balita ditemukan',
                                        style: AppTextStyles.bodyRegular
                                            .copyWith(
                                                color: AppColors.textMuted,
                                                fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverList.builder(
                              itemCount: _balitaList.length,
                              itemBuilder: (ctx, i) {
                                final item = _balitaList[i];
                                return BalitaMonitoringCard(
                                  key: ValueKey(item.id),
                                  item: item,
                                  showActions: _isKader,
                                  // Mengirim ID balita ke halaman profil/KMS yang dipilih.
                                  onLihatKms: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.kaderProfilBalita,
                                    arguments: int.tryParse(item.id),
                                  ),
                                  onEdit: _isKader
                                      ? () async {
                                          final result = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => EditBalitaScreen(
                                                balitaId: item.id,
                                                initialItem: item,
                                              ),
                                            ),
                                          );
                                          if (result == true && mounted) {
                                            _loadPage(reset: true);
                                          }
                                        }
                                      : null,
                                );
                              },
                            ),
                          ),

                        // ── FOOTER: load more indicator + info ──
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(
                                top: 12, bottom: 80, left: 16, right: 16),
                            child: Column(
                              children: [
                                if (_isLoadingMore)
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12),
                                    child: CircularProgressIndicator(
                                        color: AppColors.primaryDark,
                                        strokeWidth: 2),
                                  ),
                                if (!_isLoading)
                                  Text(
                                    _currentPage < _lastPage
                                        ? 'Menampilkan ${_balitaList.length} dari ${_summary.total} balita • Scroll untuk muat lebih'
                                        : 'Menampilkan ${_balitaList.length} dari ${_summary.total} balita terdaftar',
                                    style: AppTextStyles.captionRegular
                                        .copyWith(
                                            fontSize: 12,
                                            color: AppColors.textMuted),
                                    textAlign: TextAlign.center,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _isKader
          ? Padding(
              padding: EdgeInsets.only(
                  bottom: widget.isNestedInMainNav ? 86 : 0),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryStrong],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.38),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      await Navigator.pushNamed(
                          context, AppRoutes.kaderTambahBalita);
                      _loadPage(reset: true);
                    },
                    borderRadius: BorderRadius.circular(24),
                    splashColor: Colors.white.withValues(alpha: 0.25),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '+ Tambah Balita',
                            style: AppTextStyles.button.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  /// Memilih navigasi bawah sesuai role dan konteks layar.
  Widget? _buildBottomNav() {
    if (widget.isNestedInMainNav) return null;

    if (!_isKader) {
      return AppBottomNavBar.bidan(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanDashboard);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.bidanVerifikasi);
          }
        },
      );
    }

    return AppBottomNavBar.kader(
      currentIndex: _selectedNavIndex,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushReplacementNamed(context, AppRoutes.kaderDashboard);
        } else if (index == 2) {
          Navigator.pushReplacementNamed(context, AppRoutes.kaderJadwal);
        } else if (index == 3) {
          Navigator.pushReplacementNamed(context, AppRoutes.kaderEdukasi);
        }
      },
    );
  }

  /// Menampilkan judul monitoring dan aksi unduh laporan PDF.
  Widget _buildTitleSection() {
    final pdfUrl = _isKader
        ? ApiConfig.kaderMonitoringBalitaUnduhPdf
        : ApiConfig.bidanMonitoringBalitaUnduhPdf;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monitoring Balita',
                style: AppTextStyles.pageTitle,
              ),
              const SizedBox(height: 3),
              Text(
                'Kelola dan pantau tumbuh balita',
                style: AppTextStyles.pageSubtitle,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: () {
              FileDownloadHelper.downloadFile(
                context: context,
                url: pdfUrl,
                defaultFileName: 'rekap-monitoring-balita.pdf',
                loadingMessage: 'Mengunduh rekap monitoring...',
                successMessage: 'Rekap monitoring berhasil diunduh!',
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x060F172A),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.file_download_outlined,
                    size: 16,
                    color: Color(0xFFBE3455),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Unduh PDF',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
