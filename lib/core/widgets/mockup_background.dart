import 'package:flutter/material.dart';

/// Widget latar belakang organik yang dipakai bersama di seluruh layar.
/// Berstatus [const] sehingga Flutter tidak mengalokasikan instance baru
/// dan tidak melakukan re-render saat parent widget di-rebuild.
///
/// Opsi B — Warm White Netral: background hampir putih, blob pink sangat subtle.
/// Wajib dibungkus dalam [Stack] sebagai layer paling bawah dengan
/// [Positioned.fill] atau cukup diletakkan sebagai child pertama Stack.
class MockupBackground extends StatelessWidget {
  const MockupBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            // ── Latar dasar warm cream seperti halaman Orang Tua ────────────────────
            Container(
              color: const Color(0xFFFAF7F2),
            ),

            // ── Ambient aura atas kanan (nuansa posyandu hangat) ────────────
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFECDD3).withValues(alpha: 0.35),
                      const Color(0xFFFFF1F2).withValues(alpha: 0.15),
                      const Color(0xFFFAF7F2).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // ── Ambient aura tengah kiri ───────────
            Positioned(
              top: 260,
              left: -90,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFDE2E8).withValues(alpha: 0.25),
                      const Color(0xFFFAF7F2).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // ── Ambient aura bawah kanan ───────────
            Positioned(
              bottom: 40,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFCE7EC).withValues(alpha: 0.30),
                      const Color(0xFFF8F9FA).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
