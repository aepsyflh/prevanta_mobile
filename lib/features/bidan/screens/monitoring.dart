import 'dart:async';
import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/bidan/widgets/bidan_bottom_nav.dart';
import 'package:prevanta_mobile/features/kader/service/monitoring_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_header.dart';
import 'package:prevanta_mobile/features/widgets/monitoring_balita_card.dart';

// ─────────────────────────────────────────────
// SCREEN BIDAN MONITORING BALITA
// Server-side pagination + infinite scroll
// ─────────────────────────────────────────────
class BidanMonitoringPage extends StatefulWidget {
  const BidanMonitoringPage({super.key});

  @override
  State<BidanMonitoringPage> createState() => _BidanMonitoringPageState();
}

class _BidanMonitoringPageState extends State<BidanMonitoringPage> {
  final int _selectedNavIndex = 1;

  // Filter state — dikirim ke server
  String _searchQuery = '';
  String _filterGender = 'Semua'; // 'Semua' | 'Laki-laki' | 'Perempuan'
  String _filterStatus = 'Semua'; // 'Semua' | 'normal' | 'warning' | 'danger'
  final List<String> _genderOptions = ['Semua', 'Laki-laki', 'Perempuan'];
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

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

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

  String? get _genderParam {
    if (_filterGender == 'Laki-laki') return 'L';
    if (_filterGender == 'Perempuan') return 'P';
    return null;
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
      gender: _genderParam,
      status: _statusParam,
      role: 'bidan',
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
    if (current >= maxScroll - 200 &&
        !_isLoadingMore &&
        _currentPage < _lastPage) {
      _loadPage();
    }
  }

  List<({String label, String key, Color color, int count})> get _statusTabs =>
      [
        (label: 'Semua Status', key: 'semua', color: AppColors.primaryDark, count: _summary.total),
        (label: 'Normal', key: 'normal', color: AppColors.green, count: _summary.normal),
        (label: 'Pendek', key: 'warning', color: AppColors.amber, count: _summary.pendek),
        (label: 'Sangat Pendek', key: 'danger', color: AppColors.red, count: _summary.sangatPendek),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            _buildTitleSection(),
                            const SizedBox(height: 16),

                            // ── Search + Filter Gender ──
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.card,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                          color: AppColors.border),
                                    ),
                                    child: TextField(
                                      onChanged: (v) {
                                        _debounce?.cancel();
                                        _debounce = Timer(
                                          const Duration(milliseconds: 500),
                                          () {
                                            if (_searchQuery != v) {
                                              _searchQuery = v;
                                              _loadPage(reset: true);
                                            }
                                          },
                                        );
                                      },
                                      style: AppTextStyles.bodyRegular
                                          .copyWith(
                                              fontSize: 13,
                                              color: AppColors.textDark),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Cari nama / NIK balita...',
                                        hintStyle: AppTextStyles.bodyRegular
                                            .copyWith(
                                                fontSize: 13,
                                                color: AppColors.textMuted),
                                        prefixIcon: const Icon(
                                            Icons.search_rounded,
                                            size: 18,
                                            color: AppColors.textMuted),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 11),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  height: 42,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColors.border),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _filterGender,
                                      style: AppTextStyles.bodyRegular
                                          .copyWith(
                                              fontSize: 12,
                                              color: AppColors.textDark),
                                      icon: const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: AppColors.textBody),
                                      items: _genderOptions
                                          .map((g) => DropdownMenuItem(
                                              value: g, child: Text(g)))
                                          .toList(),
                                      onChanged: (v) {
                                        setState(
                                            () => _filterGender = v!);
                                        _loadPage(reset: true);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ),
                        )
                      else
                        ...filtered.map(
                          (item) => BalitaMonitoringCard(
                            item: item,
                            showActions: true,
                            onLihatKms: () => Navigator.pushNamed(
                              context,
                              AppRoutes.kaderProfilBalita,
                              arguments: int.tryParse(item.id) ??
                                  int.tryParse(item.id.replaceAll(RegExp(r'[^0-9]'), '')),
                            ),
                            onEdit: () {
                              // Navigasi Edit
                            },
                          ),
                        ),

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
                                    onTap: () {
                                      final newStatus = tab.key == 'semua'
                                          ? 'Semua'
                                          : tab.key;
                                      if (_filterStatus == newStatus) return;
                                      setState(
                                          () => _filterStatus = newStatus);
                                      _loadPage(reset: true);
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? tab.color
                                            : AppColors.card,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isSelected
                                              ? tab.color
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        '${tab.label} (${tab.count})',
                                        style: AppTextStyles.captionSemiBold
                                            .copyWith(
                                          fontSize: 12,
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
                            const SizedBox(height: 14),

                            // ── Header Daftar ──
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Daftar Balita',
                                  style: AppTextStyles.h3.copyWith(
                                      fontSize: 16,
                                      color: AppColors.textDark),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${_summary.total} Balita',
                                    style: AppTextStyles.captionSemiBold
                                        .copyWith(
                                      fontSize: 11,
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

                    // ── BODY ──
                    if (_isLoading)
                      const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryDark),
                        ),
                      )
                    else if (_hasError)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_off_rounded,
                                  size: 40, color: AppColors.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'Gagal memuat data. Tarik untuk refresh.',
                                style: AppTextStyles.bodyRegular.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_balitaList.isEmpty)
                      SliverFillRemaining(
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 16),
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
                                mainAxisSize: MainAxisSize.min,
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
                              onEdit: () {},
                            );
                          },
                        ),
                      ),

                    // ── FOOTER ──
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(
                            top: 8, bottom: 16, left: 16, right: 16),
                        child: Column(
                          children: [
                            if (_isLoadingMore)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 8),
                                child: CircularProgressIndicator(
                                    color: AppColors.primaryDark,
                                    strokeWidth: 2),
                              ),
                            if (!_isLoading)
                              Text(
                                _currentPage < _lastPage
                                    ? 'Menampilkan ${_balitaList.length} dari ${_summary.total} balita • Scroll untuk muat lebih'
                                    : 'Menampilkan ${_balitaList.length} dari ${_summary.total} Balita terdaftar',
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

      bottomNavigationBar: PrevantaBottomNav(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(
                context, AppRoutes.bidanDashboard);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(
                context, AppRoutes.bidanVerifikasi);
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
                'BIDAN PUSKESMAS',
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF9E385D),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Monitoring Balita',
                style: AppTextStyles.h1.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.judulhalaman,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola dan pantau data balita',
                style: AppTextStyles.bodyRegular.copyWith(
                  fontSize: 13,
                  color: const Color(0xFF6B5864),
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
}
