# Aturan Desain & Pengembangan UI Prevanta Mobile

## 1. Aturan Card Sapaan (Hero Welcome Banner) Dashboard
Untuk menjaga standar visual aplikasi tetap modern, elegan, profesional, dan berdimensi (tidak flat):

1. **Gradasi Berdimensi (Multi-Stop Gradient)**
   - Hindari background solid atau gradasi dua warna yang terlalu mirip (monoton).
   - Gunakan kombinasi gradasi multi-stop dengan arah dinamis (misal: `topLeft` ke `bottomRight`) memadukan nuansa deep brand maroon/wine (`0xFF7A1838` / `0xFF932348`), Prevanta primary dark (`0xFFB02A5A`), hingga aksen raspberry glow (`0xFFD63A5C`).

2. **Elemen Kedalaman & Ornamen Layered (Visual Depth)**
   - Wajib menggunakan `Stack` dengan dekorasi latar belakang abstrak (geometric circles, radial blur/glow, atau watermark ornamen medis/keluarga).
   - Berikan sentuhan *subtle glassmorphism* dengan border tipis beropasitas rendah (`Colors.white.withValues(alpha: 0.15)` - `0.20`).
   - Shadow kartu harus berlapis (ambient + soft drop shadow bernuansa warna tema, bukan sekadar hitam pekat).

3. **Elemen Mikro Pendukung (Badges & Glassmorphic Pills)**
   - Tanggal dan status tidak diletakkan polos tanpa aksen; bungkus dalam kapsul/pill semi-transparan dengan icon yang rapi.
   - Tambahkan badge penanda sistem/peran (misal: "PORTAL POSYANDU TERPADU" / status online aktif) sebagai aksen visual pemanis di bagian atas sapaan.
   - Tipografi sapaan memiliki hierarki kontras yang jelas antara kata sapaan dan nama kader/bidan.

4. **Prosedur Modifikasi UI**
   - **Aturan Ketat:** Jangan langsung mengubah file kode produksi tanpa menyajikan konsep desain dan mendapatkan persetujuan terlebih dahulu.

