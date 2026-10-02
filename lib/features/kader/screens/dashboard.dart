import 'package:flutter/material.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';

// Ini juga nanti ganti, make punya kita sendiri. ini sek place holder


/// Saat ini masih placeholder sederhana.
/// Berisi navigasi ke halaman Tambah Balita.
class KaderDashboardScreen extends StatelessWidget {
  const KaderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Kader'),
        automaticallyImplyLeading: false, // Hilangkan tombol back
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Info Posyandu ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0D7A5F).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 14,
                    color: Color(0xFF0D7A5F),
                  ),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Posyandu Mawar Melati — Sesi Aktif Kader',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF0D7A5F),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- Greeting ---
            const Text(
              'Selamat Datang, Kader!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Kelola data balita dan pengukuran posyandu.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 32),

            // --- Menu Card: Tambah Balita ---
            _MenuCard(
              icon: Icons.child_care_rounded,
              title: 'Tambah Balita',
              subtitle: 'Daftarkan balita baru ke posyandu',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.kaderTambahBalita);
              },
            ),

            const SizedBox(height: 12),

            // --- Menu Card: Monitoring (placeholder) ---
            _MenuCard(
              icon: Icons.monitor_weight_outlined,
              title: 'Monitoring Balita',
              subtitle: 'Lihat daftar dan data balita terdaftar',
              onTap: () {
                // TODO: Navigasi ke halaman monitoring
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget card menu dashboard.
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF8B1A1A).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF8B1A1A)),
              ),
              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
