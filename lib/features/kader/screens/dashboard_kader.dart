import 'package:flutter/material.dart';

/// Data model untuk kartu ringkasan metrik
class _SummaryMetricItem {
  final String title;
  final String value;
  final String? unit;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Color? titleColor;
  final Color? valueColor;
  final Color? borderColor;

  const _SummaryMetricItem({
    required this.title,
    required this.value,
    this.unit,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.titleColor,
    this.valueColor,
    this.borderColor,
  });
}

class DashboardKader extends StatefulWidget {
  const DashboardKader({super.key});

  @override
  State<DashboardKader> createState() => _DashboardKaderState();
}

class _DashboardKaderState extends State<DashboardKader> {
  int _currentNavIndex = 0;

  // Daftar data 6 kartu metrik pada bagian RINGKASAN HARI INI
  static const List<_SummaryMetricItem> _summaryMetrics = [
    _SummaryMetricItem(
      title: 'Total Balita',
      value: '68',
      unit: 'Jiwa',
      icon: Icons.groups_rounded,
      iconColor: Color(0xFFE11D48),
      iconBgColor: Color(0xFFFFEEF0),
    ),
    _SummaryMetricItem(
      title: 'Hadir Ditimbang',
      value: '42',
      unit: '/ 68 Balita',
      icon: Icons.scale_rounded,
      iconColor: Color(0xFF9333EA),
      iconBgColor: Color(0xFFF3E8FF),
    ),
    _SummaryMetricItem(
      title: 'Prevalensi',
      value: '21.9%',
      titleColor: Color(0xFF9E1C3F),
      valueColor: Color(0xFF9E1C3F),
      icon: Icons.insert_chart_rounded,
      iconColor: Colors.white,
      iconBgColor: Color(0xFF9E1C3F),
      borderColor: Color(0xFFFFCDD2),
    ),
    _SummaryMetricItem(
      title: 'Gizi Baik',
      value: '30',
      unit: 'Balita',
      valueColor: Color(0xFF16A34A),
      icon: Icons.check_circle_rounded,
      iconColor: Color(0xFF16A34A),
      iconBgColor: Color(0xFFDCFCE7),
    ),
    _SummaryMetricItem(
      title: 'Kondisi Pendek',
      value: '7',
      unit: 'Balita',
      valueColor: Color(0xFFD97706),
      icon: Icons.sort_rounded,
      iconColor: Color(0xFFD97706),
      iconBgColor: Color(0xFFFEF3C7),
    ),
    _SummaryMetricItem(
      title: 'Sangat Pendek',
      value: '5',
      unit: 'Balita',
      valueColor: Color(0xFFDC2626),
      icon: Icons.error_rounded,
      iconColor: Color(0xFFDC2626),
      iconBgColor: Color(0xFFFEE2E2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context); //mengambil ukuran
    final screenWidth = mediaQuery.size.width; //lebar layar
    final isCompact = screenWidth < 380; //kalau kurang dari itu, dianggap sebagai layar yang lebih kecil
    final double horizontalPadding = isCompact ? 12.0 : 16.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      body: SafeArea(
        top: true,
        bottom: false, // tidak diberi karena ada bottom navigation bar

        child: SingleChildScrollView( //ditaruh diluar column supaya seluruh isi dashboard bisa di scroll
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Bar (Logo, Posyandu Badge, Notif & Profile)
              _buildTopHeader(horizontalPadding),

              const SizedBox(height: 14),

              // Welcome Banner Hero Card
              _buildHeroWelcomeCard(horizontalPadding, isCompact),

              const SizedBox(height: 20),

              // Ringkasan Hari Ini (Section Header)
              _buildSectionHeader(
                title: 'RINGKASAN HARI INI',
                actionText: 'Posko RW 03',
                padding: horizontalPadding,
              ),
              const SizedBox(height: 10),

              // Ringkasan Hari Ini (Menggunakan LayoutBuilder & GridView)
              _buildSummaryGrid(horizontalPadding),

              const SizedBox(height: 20),

              // Analisis Longitudinal (Tren Prevalensi Stunting & Custom Chart)
              _buildLongitudinalAnalysisCard(horizontalPadding),

              const SizedBox(height: 20),

              // Status Balita Per Usia (Menggunakan LayoutBuilder & GridView)
              _buildStatusBalitaPerUsiaCard(horizontalPadding),

              const SizedBox(height: 24),

              // Footer Info
              _buildFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  //header
  Widget _buildTopHeader(double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Posyandu Location Pill
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/logo_prevanta.png',
                height: 60,
                fit: BoxFit.contain,
                semanticLabel: 'Prevanta',
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7A122E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Posyandu Jambu 77 - Desa Rowo Indah',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          // Notification & Profile Icons
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF4A4A4A),
                      size: 26,
                    ),
                    visualDensity: VisualDensity.compact,
                    splashRadius: 22,
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFBE123C),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: const Center(
                        child: Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFF7A122E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  //selamat datang
  Widget _buildHeroWelcomeCard(double horizontalPadding, bool isCompact) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF9E1C3F),
            Color(0xFF700D28),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47700D28),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),

          // Title
          Text(
            'Selamat Datang,\nKader Ibu Siti Rahayu!',
            style: TextStyle(
              color: Colors.white,
              fontSize: isCompact ? 18 : 20,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle
          const Text(
            'Kelola pencatatan antropometri serta pantau status gizi balita terpadu hari ini.',
            style: TextStyle(
              color: Color(0xE0FFFFFF),
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),

          // Date tag
          const Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Color(0xE6FFFFFF),
              ),
              SizedBox(width: 6),
              Text(
                'Kamis, 24 Oktober 2025',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // section header
  Widget _buildSectionHeader({
    required String title,
    String? actionText,
    required double padding,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, //memisah antara start dan end 
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B7280),
              letterSpacing: 0.6,
            ),
          ),
          if (actionText != null)
            Text(
              actionText,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF9E1C3F),
              ),
            ),
        ],
      ),
    );
  }

  // SUMMARY GRID (menggunakan layout builder untuk grid)
  Widget _buildSummaryGrid(double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      // LAYOUT BUILDER (Menghitung lebar aktual area container untuk menentukan
      // childAspectRatio secara dinamis agar tampilan kartu rapi & presisi / tetap proporsional)
      child: LayoutBuilder(
        builder: (context, constraints) {
          const crossAxisCount = 2;
          const crossAxisSpacing = 12.0;
          const mainAxisSpacing = 12.0;

          // Hitung lebar setiap item di dalam grid
          final itemWidth = (constraints.maxWidth - crossAxisSpacing) / crossAxisCount;
          // tinggi untuk kartu ringkasan
          const itemHeight = 86.0;
          final childAspectRatio = itemWidth / itemHeight;

          // grid view
          return GridView.builder(
            itemCount: _summaryMetrics.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              final item = _summaryMetrics[index];
              return _buildMetricCard(item);
            },
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(_SummaryMetricItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.borderColor ?? const Color(0xFFF1EBE6),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Baris Atas: Judul + Badge Ikon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: item.titleColor ?? const Color(0xFF4B5563),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor,
                  size: 17,
                ),
              ),
            ],
          ),

          // Baris Bawah: Nilai Angka + Satuan
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                item.value,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: item.valueColor ?? const Color(0xFF111827),
                  height: 1,
                ),
              ),
              if (item.unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  item.unit!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // analisis card
  Widget _buildLongitudinalAnalysisCard(double horizontalPadding) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Kategori, Judul, Subtitle & Tombol Ekspor
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFFBE123C),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'ANALISIS LONGITUDINAL',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6B7280),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tren Prevalensi Stunting',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Periode Mei – Oktober 2025',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Banner Evaluasi 6 Bulan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFFDC2626),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Evaluasi Kinerja 6 Bulan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Tren Membaik',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF475569),
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: 'Prevalensi turun konsisten dari ',
                      ),
                      TextSpan(
                        text: '26.5%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      TextSpan(text: ' ke '),
                      TextSpan(
                        text: '21.9%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      TextSpan(
                        text: ' didukung intervensi PMT protein hewani.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // [LAYOUT BUILDER] Memastikan area grafik menyesuaikan lebar card secara responsif
          LayoutBuilder(
            builder: (context, chartConstraints) {
              return SizedBox(
                height: 180,
                width: chartConstraints.maxWidth,
                child: CustomPaint(
                  painter: _StuntingPrevalenceChartPainter(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Tag Verifikasi Penurunan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: Color(0xFF10B981),
                ),
                SizedBox(width: 6),
                Text(
                  'Penurunan stunting 6 bulan berturut-turut terverifikasi',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // status balita per usia
  Widget _buildStatusBalitaPerUsiaCard(double horizontalPadding) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kategori Status Balita
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.apartment_rounded,
                    color: Color(0xFFBE123C),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'STATUS BALITA PER USIA',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Klasifikasi status baku TB/U & BB/U',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'WHO Antropometri',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Grup 1: 0 - 23 Bulan (1000 HPK)
          _buildAgeCategoryGroup(
            indicatorColor: const Color(0xFFBE123C),
            ageRange: '0 – 23 Bulan',
            tag: '1000 HPK',
            total: '24',
            normalCount: '18 Anak',
            pendekCount: '4 Anak',
            sangatPendekCount: '2 Anak',
          ),

          const SizedBox(height: 12),

          // Grup 2: 24 - 59 Bulan
          _buildAgeCategoryGroup(
            indicatorColor: const Color(0xFF64748B),
            ageRange: '24 – 59 Bulan',
            total: '18',
            normalCount: '12 Anak',
            pendekCount: '3 Anak',
            sangatPendekCount: '3 Anak',
          ),

          const SizedBox(height: 14),

          // Bar Total Diukur Hari Ini
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Total Diukur Hari Ini',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  '42 / 68 Anak',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Kotak Peringatan Periode Emas (1000 HPK)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFFD97706),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF92400E),
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: 'Fokus Periode Emas (1000 HPK): ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: 'Terdapat ',
                        ),
                        TextSpan(
                          text: '6 balita usia < 2 tahun',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' berstatus indikasi stunting yang butuh konseling ASI eksklusif & intervensi PMT harian.',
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
    );
  }

  Widget _buildAgeCategoryGroup({
    required Color indicatorColor,
    required String ageRange,
    String? tag,
    required String total,
    required String normalCount,
    required String pendekCount,
    required String sangatPendekCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // Header Baris Kategori
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ageRange,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  if (tag != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                'Total: $total',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // [LAYOUT BUILDER & GRIDVIEW] Menampilkan 3 kartu sub-stat dalam Grid responsif
          LayoutBuilder(
            builder: (context, constraints) {
              const crossAxisCount = 3;
              const spacing = 8.0;
              final itemWidth = (constraints.maxWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount;
              const itemHeight = 52.0;
              final childAspectRatio = itemWidth / itemHeight;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspectRatio,
                children: [
                  _buildSubStatBox(
                    label: 'Normal',
                    count: normalCount,
                    countColor: const Color(0xFF059669),
                  ),
                  _buildSubStatBox(
                    label: 'Pendek',
                    count: pendekCount,
                    countColor: const Color(0xFFD97706),
                  ),
                  _buildSubStatBox(
                    label: 'S. Pendek',
                    count: sangatPendekCount,
                    countColor: const Color(0xFFDC2626),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubStatBox({
    required String label,
    required String count,
    required Color countColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            count,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: countColor,
            ),
          ),
        ],
      ),
    );
  }

  // footer
  Widget _buildFooter() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Prevanta Kader v2.4 • Desa Sukamaju',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  //bottom navigation bar
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF881337),
        unselectedItemColor: const Color(0xFF94A3B8),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon(Icons.home_rounded),
            ),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon(Icons.sentiment_satisfied_alt_rounded),
            ),
            label: 'Monitoring',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon(Icons.calendar_month_outlined),
            ),
            label: 'Jadwal',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon(Icons.menu_book_rounded),
            ),
            label: 'Edukasi',
          ),
        ],
      ),
    );
  }
}

//line chart
class _StuntingPrevalenceChartPainter extends CustomPainter {
  final List<String> months = ['Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt (Kini)'];
  final List<double> values = [26.5, 25.2, 24.0, 23.1, 22.4, 21.9];

  @override
  void paint(Canvas canvas, Size size) {
    const double topPadding = 30.0;
    const double bottomPadding = 36.0;
    const double leftPadding = 24.0;
    const double rightPadding = 28.0;

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    const double minY = 18.0;
    const double maxY = 28.0;

    // Hitung koordinat (x, y) untuk setiap titik
    final List<Offset> points = [];
    for (int i = 0; i < values.length; i++) {
      final double x = leftPadding + (i / (values.length - 1)) * chartWidth;
      final double normalizedY = (values[i] - minY) / (maxY - minY);
      final double y = topPadding + (1 - normalizedY) * chartHeight;
      points.add(Offset(x, y));
    }

    // Gambar Garis Putus-putus Target Nasional
    const double targetVal = 19.5;
    final double targetY =
        topPadding + (1 - ((targetVal - minY) / (maxY - minY))) * chartHeight;

    final Paint targetPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const double dashWidth = 4.0;
    const double dashSpace = 4.0;
    double startX = leftPadding - 10;
    final double endX = size.width - 10;

    while (startX < endX) {
      canvas.drawLine(
        Offset(startX, targetY),
        Offset(startX + dashWidth > endX ? endX : startX + dashWidth, targetY),
        targetPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Teks Label Target Nasional
    const TextSpan targetSpan = TextSpan(
      text: 'Target Nasional',
      style: TextStyle(
        color: Color(0xFF059669),
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
      ),
    );
    final TextPainter targetTp = TextPainter(
      text: targetSpan,
      textDirection: TextDirection.ltr,
    );
    targetTp.layout();
    targetTp.paint(
      canvas,
      Offset(size.width - targetTp.width - 6, targetY - targetTp.height - 3),
    );

    // Gambar Gradien Area di Bawah Garis
    final Path areaPath = Path();
    areaPath.moveTo(points.first.dx, targetY);
    areaPath.lineTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      areaPath.lineTo(points[i].dx, points[i].dy);
    }
    areaPath.lineTo(points.last.dx, targetY);
    areaPath.close();

    final Paint fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x339E1C3F),
          Color(0x039E1C3F),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromPoints(
          const Offset(0, topPadding),
          Offset(0, targetY),
        ),
      );

    canvas.drawPath(areaPath, fillPaint);

    // Gambar Garis Tren
    final Path linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final Paint linePaint = Paint()
      ..color = const Color(0xFF9E1C3F)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // 4. Gambar Titik dan Label Nilai Persentase
    final Paint dotPaint = Paint()
      ..color = const Color(0xFF9E1C3F)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length; i++) {
      final Offset pt = points[i];
      canvas.drawCircle(pt, 3.2, dotPaint);

      final bool isLast = i == points.length - 1;

      if (!isLast) {
        final TextSpan valSpan = TextSpan(
          text: '${values[i].toStringAsFixed(1)}%',
          style: const TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        );
        final TextPainter valTp = TextPainter(
          text: valSpan,
          textDirection: TextDirection.ltr,
        );
        valTp.layout();
        valTp.paint(
          canvas,
          Offset(pt.dx - valTp.width / 2, pt.dy - valTp.height - 4),
        );
      } else {
        // Badge Titik Terakhir (21.9%)
        const String text = '21.9%';
        const TextStyle badgeStyle = TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        );
        final TextPainter badgeTp = TextPainter(
          text: const TextSpan(text: text, style: badgeStyle),
          textDirection: TextDirection.ltr,
        );
        badgeTp.layout();

        const double pillPadH = 6.0;
        const double pillPadV = 2.5;
        final double pillW = badgeTp.width + pillPadH * 2;
        final double pillH = badgeTp.height + pillPadV * 2;
        final Rect pillRect = Rect.fromCenter(
          center: Offset(pt.dx - 2, pt.dy - pillH / 2 - 4),
          width: pillW,
          height: pillH,
        );

        final Paint pillPaint = Paint()
          ..color = const Color(0xFF7A122E)
          ..style = PaintingStyle.fill;

        canvas.drawRRect(
          RRect.fromRectAndRadius(pillRect, const Radius.circular(10)),
          pillPaint,
        );

        badgeTp.paint(
          canvas,
          Offset(pillRect.left + pillPadH, pillRect.top + pillPadV),
        );
      }

      // Label Bulan pada Sumbu X
      final bool isCurrent = i == months.length - 1;
      final TextSpan monthSpan = TextSpan(
        text: months[i],
        style: TextStyle(
          color: isCurrent ? const Color(0xFF881337) : const Color(0xFF6B7280),
          fontSize: 10,
          fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
        ),
      );
      final TextPainter monthTp = TextPainter(
        text: monthSpan,
        textDirection: TextDirection.ltr,
      );
      monthTp.layout();
      monthTp.paint(
        canvas,
        Offset(pt.dx - monthTp.width / 2, size.height - bottomPadding + 14),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
