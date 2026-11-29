import 'package:flutter/material.dart';
import 'package:prevanta_mobile/core/config/api_config.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/kader/models/profil_balita.dart';
import 'package:prevanta_mobile/features/kader/screens/catat_pengukuran.dart';
import 'package:prevanta_mobile/features/kader/service/profil_balita_service.dart';
import 'package:prevanta_mobile/features/kader/widgets/kader_growth_chart_card.dart';

class KaderProfilBalitaPage extends StatefulWidget {
  const KaderProfilBalitaPage({super.key});

  @override
  State<KaderProfilBalitaPage> createState() => _KaderProfilBalitaPageState();
}

class _KaderProfilBalitaPageState extends State<KaderProfilBalitaPage> {
  final ProfilBalitaService _service = ProfilBalitaService();
  Future<ProfilBalita>? _profilFuture;
  int? _balitaId;
  int _selectedHistoryTab = 0;
  String _activeChartKey = 'tb-u';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argument = ModalRoute.of(context)?.settings.arguments;
    final id = argument is int ? argument : int.tryParse('$argument');
    if (id != null && id != _balitaId) {
      _balitaId = id;
      _profilFuture = _service.getProfil(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _balitaId == null
                  ? _buildError('Data balita tidak ditemukan.')
                  : FutureBuilder<ProfilBalita>(
                      future: _profilFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryDark,
                            ),
                          );
                        }
                        if (snapshot.hasError || !snapshot.hasData) {
                          return _buildError(
                            snapshot.error?.toString().replaceFirst(
                                  'Exception: ',
                                  '',
                                ) ??
                                'Profil balita gagal dimuat.',
                          );
                        }
                        return _buildProfile(snapshot.data!);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: Colors.white,
    child: Row(
      children: [
        TextButton.icon(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.chevron_left, size: 20),
          label: const Text('Kembali'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            padding: EdgeInsets.zero,
          ),
        ),
        const Spacer(),
        const Icon(Icons.place_outlined, size: 14, color: AppColors.green),
        const SizedBox(width: 4),
        Text(
          'Posyandu',
          style: AppTextStyles.captionMedium.copyWith(
            color: AppColors.greenDark,
          ),
        ),
      ],
    ),
  );

  Widget _buildProfile(ProfilBalita profil) => RefreshIndicator(
    color: AppColors.primaryDark,
    onRefresh: () async {
      setState(() => _profilFuture = _service.getProfil(profil.id));
      await _profilFuture;
    },
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        Text(
          'Profil Balita',
          style: AppTextStyles.h1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.judulhalaman,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Tumbuh kembang anak & riwayat Posyandu',
          style: AppTextStyles.bodyRegular.copyWith(
            fontSize: 13,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 16),
        if (AuthService.currentUser?.role.toLowerCase() != 'bidan') ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
            onPressed: () async {
              final saved = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => CatatPengukuranPage(profil: profil),
                ),
              );
              if (saved == true && mounted) {
                setState(() => _profilFuture = _service.getProfil(profil.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pengukuran berhasil disimpan.'),
                    backgroundColor: AppColors.greenDark,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: Text(
              'Catat Pengukuran Hari Ini',
              style: AppTextStyles.button.copyWith(fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ],
        _ProfileCard(profil: profil),
        const SizedBox(height: 16),
        KaderGrowthChartCard(
          activeChartKey: _activeChartKey,
          onChartTabChanged: (chartKey) {
            setState(() => _activeChartKey = chartKey);
          },
          charts: profil.webGrowthCharts,
        ),
        const SizedBox(height: 16),
        _buildHistoryTabs(),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedHistoryTab == 0
                  ? 'RIWAYAT PENGUKURAN BERKALA'
                  : 'RIWAYAT IMUNISASI & VITAMIN',
              style: AppTextStyles.captionSemiBold.copyWith(
                letterSpacing: .6,
                color: AppColors.textBody,
              ),
            ),
            Text(
              'Semua data',
              style: AppTextStyles.captionRegular.copyWith(fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_selectedHistoryTab == 0)
          if (profil.pengukuran.isEmpty)
            _EmptyHistory(message: 'Belum ada riwayat pengukuran.')
          else
            ...profil.pengukuran.map((item) => _MeasurementCard(item: item))
        else if (profil.riwayatLayanan.isEmpty)
          _EmptyHistory(message: 'Belum ada riwayat imunisasi atau vitamin.')
        else
          ...profil.riwayatLayanan.map(
            (item) => _ServiceHistoryCard(item: item),
          ),
      ],
    ),
  );

  Widget _buildHistoryTabs() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFE8EDF2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Expanded(
          child: _HistoryTabButton(
            title: 'Pengukuran Antropometri',
            icon: Icons.bar_chart_rounded,
            selected: _selectedHistoryTab == 0,
            onTap: () => setState(() => _selectedHistoryTab = 0),
          ),
        ),
        Expanded(
          child: _HistoryTabButton(
            title: 'Imunisasi & Vit',
            icon: Icons.vaccines_outlined,
            selected: _selectedHistoryTab == 1,
            onTap: () => setState(() => _selectedHistoryTab = 1),
          ),
        ),
      ],
    ),
  );

  Widget _buildError(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyRegular,
          ),
          const SizedBox(height: 12),
          if (_balitaId != null)
            OutlinedButton(
              onPressed: () => setState(
                () => _profilFuture = _service.getProfil(_balitaId!),
              ),
              child: const Text('Coba Lagi'),
            ),
          TextButton(
            onPressed: () => Navigator.maybePop(context),
            child: const Text('Kembali'),
          ),
        ],
      ),
    ),
  );
}

class _ProfileCard extends StatelessWidget {
  final ProfilBalita profil;
  const _ProfileCard({required this.profil});

  @override
  Widget build(BuildContext context) {
    final isBoy = profil.jenisKelamin.toUpperCase().startsWith('L');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      profil.nama.trim().isNotEmpty
                          ? profil.nama.trim()[0].toUpperCase()
                          : 'B',
                      style: AppTextStyles.h2.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isBoy ? const Color(0xFF2563EB) : AppColors.primaryDark,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: Text(
                        isBoy ? 'L' : 'P',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profil.nama,
                      style: AppTextStyles.bodySemiBold.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID Balita: ${profil.kode}',
                      style: AppTextStyles.captionRegular,
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(
                      status: profil.pengukuran.isEmpty
                          ? 'Belum ada pengukuran'
                          : profil.pengukuran.first.status,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.borderSoft),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ProfileField(label: 'NIK', value: profil.nik),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileField(
                  label: 'Tgl Lahir & Usia',
                  value:
                      '${profil.tanggalLahir} (${_ageLabel(profil.usiaBulan)})',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ProfileField(
                  label: profil.hubunganOrangTua,
                  value: profil.orangTua,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileField(label: 'Domisili', value: profil.domisili),
              ),
            ],
          ),
          if (profil.pengukuran.isNotEmpty &&
              profil.pengukuran.first.status.toLowerCase().contains(
                'sangat pendek',
              )) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppColors.redTint,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: AppColors.redBorder),
              ),
              child: Text(
                'Status Tindak Lanjut: Perlu pemantauan dari tenaga kesehatan',
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: AppColors.red,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTextStyles.captionRegular.copyWith(fontSize: 10)),
      const SizedBox(height: 2),
      Text(
        value,
        style: AppTextStyles.captionMedium.copyWith(
          fontSize: 10.5,
          color: AppColors.textDark,
        ),
      ),
    ],
  );
}

class _MeasurementCard extends StatelessWidget {
  final RiwayatPengukuran item;
  const _MeasurementCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final tone = _statusColor(item.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primaryDark,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pemeriksaan Usia ${_ageLabel(item.usiaBulan)}',
                      style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12),
                    ),
                    Text(
                      '${item.tanggal} • Posyandu',
                      style: AppTextStyles.captionRegular.copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              _VerificationBadge(verified: item.terverifikasi),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.borderSoft),
          ),
          Row(
            children: [
              Expanded(
                child: _MeasurementMetric(
                  label: 'Tinggi (TB)',
                  value: _format(item.tinggi),
                  unit: 'cm',
                  note: _zLabel(item.zScore, item.status),
                  color: tone,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MeasurementMetric(
                  label: 'Berat (BB)',
                  value: _format(item.berat),
                  unit: 'kg',
                  note: 'Tercatat',
                  color: AppColors.greenDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MeasurementMetric(
                  label: 'LiLA',
                  value: _format(item.lila),
                  unit: 'cm',
                  note: item.lila > 0 ? 'Tercatat' : 'Belum diukur',
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MeasurementMetric(
                  label: 'Lingkar Kepala',
                  value: _format(item.lingkarKepala),
                  unit: 'cm',
                  note: item.lingkarKepala > 0 ? 'Tercatat' : 'Belum diukur',
                  color: AppColors.greenDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeasurementMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String note;
  final Color color;
  const _MeasurementMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 82),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color == AppColors.red
          ? const Color(0xFFFFF5F6)
          : const Color(0xFFF7F9FB),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(
        color: color == AppColors.red
            ? AppColors.redBorder
            : AppColors.borderSoft,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.captionSemiBold.copyWith(fontSize: 9.5),
        ),
        const SizedBox(height: 5),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: AppTextStyles.bodySemiBold.copyWith(
                  fontSize: 16,
                  color: AppColors.textDark,
                ),
              ),
              TextSpan(
                text: ' $unit',
                style: AppTextStyles.captionRegular.copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
        Text(
          note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.captionSemiBold.copyWith(
            fontSize: 9,
            color: color,
          ),
        ),
      ],
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Text(
        status,
        style: AppTextStyles.captionSemiBold.copyWith(
          fontSize: 9,
          color: color,
        ),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  final bool verified;
  const _VerificationBadge({required this.verified});

  @override
  Widget build(BuildContext context) {
    final color = verified ? AppColors.greenDark : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: verified ? AppColors.greenTint : AppColors.amberTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.verified_rounded : Icons.schedule_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            verified ? 'Verif Bidan' : 'Menunggu',
            style: AppTextStyles.captionSemiBold.copyWith(
              fontSize: 9,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTabButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _HistoryTabButton({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.primaryDark : Colors.transparent,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : AppColors.textBody,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.captionSemiBold.copyWith(
                  fontSize: 10,
                  color: selected ? Colors.white : AppColors.textBody,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ServiceHistoryCard extends StatelessWidget {
  final RiwayatLayanan item;
  const _ServiceHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isVitamin = item.jenis == 'vitamin';
    final icon = isVitamin
        ? Icons.medication_outlined
        : Icons.vaccines_outlined;
    final color = item.status == 'Sudah diberikan'
        ? AppColors.greenDark
        : AppColors.amber;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isVitamin ? AppColors.amberTint : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 19,
              color: isVitamin ? AppColors.amber : AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: AppTextStyles.bodySemiBold.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.tanggal} • ${item.petugas}',
                  style: AppTextStyles.captionRegular.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: color == AppColors.greenDark
                  ? AppColors.greenTint
                  : AppColors.amberTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              item.status,
              style: AppTextStyles.captionSemiBold.copyWith(
                fontSize: 9,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget avatar balita: foto dari server → inisial nama → icon gender.
class _AvatarBalita extends StatelessWidget {
  final ProfilBalita profil;
  final bool isBoy;
  const _AvatarBalita({required this.profil, required this.isBoy});

  @override
  Widget build(BuildContext context) {
    final fotoUrl = profil.fotoProfil != null
        ? ApiConfig.resolveStorageUrl(profil.fotoProfil)
        : null;

    final isCustomPhoto = fotoUrl != null &&
        fotoUrl.isNotEmpty &&
        !fotoUrl.contains('ui-avatars.com');

    // Ada foto upload asli dari server
    if (isCustomPhoto) {
      return CircleAvatar(
        radius: 27,
        backgroundColor: AppColors.primaryDark,
        child: ClipOval(
          child: Image.network(
            fotoUrl,
            width: 54,
            height: 54,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _fallbackInisial(),
          ),
        ),
      );
    }

    // Inisial brand Prevanta (#B02A5A + teks putih) seperti di web
    return _fallbackInisial();
  }

  Widget _fallbackInisial() {
    final inisial = profil.inisial;
    if (inisial != null && inisial.isNotEmpty) {
      return CircleAvatar(
        radius: 27,
        backgroundColor: AppColors.primaryDark,
        child: Text(
          inisial,
          style: AppTextStyles.bodySemiBold.copyWith(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    // Fallback icon gender jika tidak ada nama/inisial
    return CircleAvatar(
      radius: 27,
      backgroundColor: AppColors.primaryDark,
      child: _fallbackIcon(isBoy),
    );
  }

  Widget _fallbackIcon(bool isBoy) => Icon(
    isBoy ? Icons.boy_rounded : Icons.girl_rounded,
    color: Colors.white,
    size: 32,
  );
}

class _EmptyHistory extends StatelessWidget {
  final String message;
  const _EmptyHistory({required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: _cardDecoration(),
    child: Center(child: Text(message, style: AppTextStyles.captionMedium)),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.borderSoft),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: .035),
      blurRadius: 12,
      offset: const Offset(0, 3),
    ),
  ],
);

Color _statusColor(String status) {
  final normalized = status.toLowerCase();
  if (normalized.contains('sangat pendek') || normalized.contains('buruk')) {
    return AppColors.red;
  }
  if (normalized.contains('pendek') || normalized.contains('kurang')) {
    return AppColors.amber;
  }
  return AppColors.greenDark;
}

String _ageLabel(int months) => months >= 12
    ? '${months ~/ 12} Tahun${months % 12 == 0 ? '' : ' ${months % 12} Bulan'}'
    : '$months Bulan';

String _format(double value) =>
    value == 0 ? '-' : value.toStringAsFixed(1).replaceAll('.', ',');

String _zLabel(double? zScore, String status) => zScore == null
    ? status
    : 'Z-Score: ${zScore.toStringAsFixed(2).replaceAll('.', ',')} SD • $status';
