import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/widgets/app_bottom_nav_bar.dart';
import 'package:prevanta_mobile/features/kader/screens/edit_balita.dart';
import 'package:prevanta_mobile/features/kader/service/monitoring_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// SCREEN KADER MONITORING BALITA
// Server-side pagination + infinite scroll
// ─────────────────────────────────────────────
class KaderMonitoringPage extends StatefulWidget {
  const KaderMonitoringPage({super.key});

  @override
  State<KaderMonitoringPage> createState() => _KaderMonitoringPageState();
}

class _KaderMonitoringPageState extends State<KaderMonitoringPage> {
  final int _selectedNavIndex = 1;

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
  bool _isLoading = true;      // loading page pertama
  bool _isLoadingMore = false; // loading page berikutnya (infinite scroll)
  bool _hasError = false;

  // Scroll controller untuk infinite scroll
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── Konversi tab key ke status param API ──
  String? get _statusParam {
    switch (_filterStatus) {
      case 'normal':
        return 'normal';
      case 'warning':
        return 'pendek';
      case 'danger':
        return 'sangat_pendek';
      default:
        return null; // Semua
    }
  }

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
      role: 'kader',
    );

    if (!mounted) return;
    setState(() {
      if (reset) {
        _summary = result.summary;
        _balitaList.clear();
        _isLoading = false;
      } else {
        _isLoadingMore = false;
      }
      _balitaList.addAll(result.balita);
      _currentPage = result.meta.currentPage;
      _lastPage = result.meta.lastPage;
      _hasError = !result.success && result.balita.isEmpty;
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    // Trigger load more saat 200px sebelum ujung bawah
    if (current >= maxScroll - 200 &&
        !_isLoadingMore &&
        _currentPage < _lastPage) {
      _loadPage();
    }
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchQuery != v) {
        _searchQuery = v;
        _loadPage(reset: true);
      }
    });
  }

  void _onTabChanged(String key) {
    HapticFeedback.lightImpact();
    final newStatus = key == 'semua' ? 'Semua' : key;
    if (_filterStatus == newStatus) return;
    setState(() => _filterStatus = newStatus);
    _loadPage(reset: true);
  }

  List<({String label, String key, Color color})> get _statusTabs => [
        (label: 'Semua', key: 'semua', color: AppColors.primaryDark),
        (label: 'Normal', key: 'normal', color: AppColors.green),
        (label: 'Pendek', key: 'warning', color: AppColors.amber),
        (label: 'Sangat Pendek', key: 'danger', color: AppColors.red),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF6F7),
      body: Stack(
        children: [
          _buildMockupBackground(),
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
                            padding:
                                const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                _buildTitleSection(),
                                const SizedBox(height: 16),

                                // ── Search Bar ──
                                Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFF0E5EB),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFBE3455)
                                            .withValues(alpha: 0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: _onSearchChanged,
                                    style: AppTextStyles.bodyRegular.copyWith(
                                      fontSize: 13.5,
                                      color: AppColors.textDark,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Cari nama balita atau 16 digit NIK...',
                                      hintStyle:
                                          AppTextStyles.bodyRegular.copyWith(
                                        fontSize: 13,
                                        color: AppColors.textMuted,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: AppColors.textMuted,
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
                                                color: AppColors.textMuted,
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
                                          margin: const EdgeInsets.only(
                                              right: 8),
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
                                                  : const Color(0xFFE8E2D9),
                                              width: isSelected ? 1.2 : 1.0,
                                            ),
                                            boxShadow: isSelected
                                                ? [
                                                    BoxShadow(
                                                      color: tab.color
                                                          .withValues(
                                                              alpha: 0.28),
                                                      blurRadius: 8,
                                                      offset:
                                                          const Offset(0, 3),
                                                    ),
                                                  ]
                                                : [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withValues(
                                                              alpha: 0.02),
                                                      blurRadius: 4,
                                                      offset:
                                                          const Offset(0, 1),
                                                    ),
                                                  ],
                                          ),
                                          child: Text(
                                            tab.label,
                                            style: AppTextStyles.captionSemiBold
                                                .copyWith(
                                              fontSize: 12.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.textBody,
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
                                    Text(
                                      'Daftar Balita',
                                      style: AppTextStyles.h3.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFDECEF),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        border: Border.all(
                                            color: const Color(0xFFF8CCD7),
                                            width: 0.8),
                                      ),
                                      child: Text(
                                        '${_summary.total} Data',
                                        style: AppTextStyles.captionSemiBold
                                            .copyWith(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDark,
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
                                    color: AppColors.primaryDark),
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
                                padding: const EdgeInsets.symmetric(
                                    vertical: 36),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border:
                                      Border.all(color: AppColors.border),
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
                                  showActions: true,
                                  onLihatKms: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.kaderProfilBalita,
                                    arguments: int.tryParse(item.id),
                                  ),
                                  onEdit: () async {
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
                                  },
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

      floatingActionButton: Container(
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
              await Navigator.pushNamed(context, AppRoutes.kaderTambahBalita);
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

      bottomNavigationBar: AppBottomNavBar.kader(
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
      ),
    );
  }

  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KADER POSYANDU',
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 11,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Monitoring Balita',
                style: AppTextStyles.h1.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppColors.judulhalaman,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola dan pantau data balita',
                style: AppTextStyles.bodyRegular.copyWith(
                  fontSize: 13,
                  color: const Color(0xFF475569),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mengunduh rekap monitoring...'),
                  duration: Duration(milliseconds: 1000),
                ),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: const Color(0xFFE5D5DB), width: 1.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.download_rounded,
                      color: Color(0xFF9E1F4D), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Rekap',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9E1F4D),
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

  Widget _buildMockupBackground() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFF0F3),
                    Color(0xFFFDF6F8),
                    Color(0xFFFAF7F6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      const Color(0xFFFDE4EA).withValues(alpha: 0.6),
                ),
              ),
            ),
            Positioned(
              top: 220,
              left: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      const Color(0xFFFDE8EE).withValues(alpha: 0.45),
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              right: -80,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      const Color(0xFFFDE2E8).withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
