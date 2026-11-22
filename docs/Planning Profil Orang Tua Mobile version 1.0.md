# Planning & Spesifikasi Teknis: Fitur Halaman Profil Orang Tua Mobile (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0 (Final — Terkunci)`  
> Dokumen ini disusun untuk **Tahap 2, 3, & 4 (Planning, Spesifikasi Teknis, & Keputusan Terkunci)** pada proyek mobile **`prevanta_mobile` (Flutter)** beserta integrasi REST API pada backend **`prevanta` (Laravel)**. Tidak ada file kode produksi yang diubah pada tahap penyusunan planning ini. Seluruh rincian di bawah menjadi *Single Source of Truth (SSOT)* resmi untuk penyusunan panduan kode siap tempel (*manual copy-paste*) secara bertahap di **Tahap 5**.

---

## 1. Bedah Gambar Desain Mobile (UI Breakdown & Theme Mapping)

![Referensi Desain Halaman Profil Orang Tua Mobile](C:/Users/Ahmad Naufal/.gemini/antigravity/brain/4bad04ec-0bac-486d-bf01-01544c94f645/.user_uploaded/media_1795365616191_a28d40f4.png)

### 1.1. Hierarki Widget & Struktur Layar

```mermaid
flowchart TD
    Scaffold["Scaffold (bg: AnakkuColors.background #FAF7F2)"]
    Scaffold --> SafeArea["SafeArea -> RefreshIndicator -> SingleChildScrollView"]
    Scaffold --> BottomNav["BottomNav 4 Tab (Dashboard | Riwayat | Edukasi | Profil [Aktif])"]

    SafeArea --> AppBar["1. PrevantaAppBar (Logo, Posyandu, Bell Notifikasi, Avatar Foto/Inisial + Dot Online)"]
    SafeArea --> Header["2. Page Header (Judul + Subjudul)"]
    SafeArea --> HeroCard["3. Hero Profile Card (Multi-Stop Gradient sesuai GEMINI.md)"]
    SafeArea --> CardIdentitas["4. Card Informasi Identitas & Kontak (4 Field Editable + Box Domisili)"]
    SafeArea --> CardSandi["5. Card Ubah Kata Sandi (Alert Amber + 2 Field Password Opsional)"]
    SafeArea --> ActionRow["6. Action Buttons Row (Batal + Simpan Perubahan)"]
    SafeArea --> LogoutBtn["7. Tombol Keluar Akun (Full Width Outlined Soft Red)"]

    AppBar -.->|Tap Avatar Pojok Kanan Atas| ModalLogout["Dialog Konfirmasi Keluar Akun (dengan Foto Profil / Inisial)"]
    LogoutBtn -.->|Tap Keluar Akun| ModalLogout
    HeroCard -.->|Tap Tombol Ubah Foto Profil| PickerGaleri["ImagePicker Galeri + Validasi Ekstensi & Ukuran <= 2 MB"]
    ActionRow -.->|Tap Simpan Perubahan| ModalSimpan["Dialog Konfirmasi Simpan Perubahan (Versi Kompak Mobile)"]
```

### 1.2. Rincian Komponen per Area Layar

1. **Top AppBar / Header ([PrevantaAppBar](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L82-L420)) — Pengecualian Wajib (TETAP / DILARANG UBAH DESAIN HEADER):**
   - **Aturan Ketat:** Halaman Profil Orang Tua **wajib langsung memakai ulang widget `PrevantaAppBar` eksisting** yang sudah digunakan di halaman *Dashboard (Anakku)*, *Riwayat*, *Edukasi*, dan *KMS*. **Dilarang mengubah desain, struktur, padding, tipografi, maupun gaya visual header** agar mengikuti mockup Stitch AI (misal: **jangan** ubah logo `assets/images/logo.png` menjadi kotak maroon, **jangan** tambah lingkaran putih di belakang ikon lonceng, dan **jangan** ubah jarak/ukuran elemen header).
   - **Penyesuaian Fungsional Satu-Satunya (Konten Avatar Foto Profil):**
     - Di dalam lingkaran avatar `34×34` eksisting pada `PrevantaAppBar` (tanpa mengubah ukuran, warna latar fallback `0xFFFDE8E8`, maupun posisi *online dot* hijau), tampilkan **foto profil orang tua (`resolvedFotoProfilUrl`)** menggunakan `ClipOval` + `Image.network(..., fit: BoxFit.cover)` apabila tersedia, dan otomatis *fallback* ke inisial huruf pertama bila foto belum ada atau gagal dimuat.
     - Ketika avatar diketuk, **tetap membuka pop-up dialog konfirmasi Logout (`_showLogoutDialog`)** — bukan navigasi ke halaman Profil (karena akses halaman Profil sudah memiliki tab sendiri di `BottomNav`).
     - Avatar besar `60×60` di dalam pop-up dialog Logout juga **disesuaikan untuk menampilkan foto profil orang tua** (fallback ke inisial huruf bila belum ada foto).

   ![Referensi Header Eksisting Halaman Lain Mobile yang Wajib Dipertahankan](C:/Users/Ahmad Naufal/.gemini/antigravity/brain/4bad04ec-0bac-486d-bf01-01544c94f645/.user_uploaded/media_1795366053324_e12a95cb.png)

   ![Referensi Pop-up Logout Existing yang Disesuaikan dengan Foto Profil](C:/Users/Ahmad Naufal/.gemini/antigravity/brain/4bad04ec-0bac-486d-bf01-01544c94f645/.user_uploaded/media_1795365616187_be6059c7.png)

2. **Section 1 — Page Header:**
   - **Judul:** `Profil & Pengaturan Akun` (`22–24sp`, tebal, warna `AnakkuColors.textDark`).
   - **Subjudul:** `Kelola identitas akun, kontak, foto profil orang tua, dan keamanan kata sandi Anda.` (`12.5–13sp`, warna `AnakkuColors.textMuted`).

3. **Section 2 — Hero Identity & Foto Profil Card *(Mematuhi 100% Aturan `GEMINI.md`)*:**

   ![Detail Desain Hero Profile Card Terbaru](C:/Users/Ahmad Naufal/.gemini/antigravity/brain/4bad04ec-0bac-486d-bf01-01544c94f645/.user_uploaded/media_1795365616187_c82a3ccd.png)

   - **Gradasi Multi-Stop & Kedalaman (`Stack`):** Memakai token [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L17-L21) (`heroGradientStart #6E142F` → `heroGradientMid #9E234F` → `heroGradientEnd #D63A5C`) arah `topLeft` ke `bottomRight`, border *glassmorphism* tipis (`Colors.white.withValues(alpha: 0.18)`), *layered soft drop shadow* bernuansa maroon/wine, serta ornamen lingkaran abstrak transparan di sisi kanan dan watermark samar di kanan bawah (seragam dengan [WelcomeBanner](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L422-L609)).
   - **Baris Badge Atas:** Hanya menampilkan **1 kapsul *glassmorphic*** di kiri atas: **`★ PROFIL ORANG TUA`** dengan ikon bintang emas (`AppColors.heroGold #FFD700`). Badge `ID: ORG-...` **dihapus** sesuai keputusan final.
   - **Area Identitas Utama:**
     - Avatar lingkaran (`72–76px`) berbingkai putih bersih **tanpa ikon kamera overlay** (mendukung *live preview* dari `FileImage` lokal saat foto baru dipilih, `NetworkImage` dari server, atau inisial huruf bila kosong/dihapus).
     - Nama lengkap orang tua (putih tebal) + ikon centang hijau terverifikasi (`Icons.verified_rounded`).
     - Teks `NIK: <16 digit>` dan `Terdaftar di Posyandu RW 03` *(read-only, sesuai mockup mobile)*.
   - **Baris Pill Read-Only:** Dua kapsul *glassmorphic* untuk `hubungan_dengan_balita` (`Orang Tua / Wali` / `Wali`) dan `jenis_kelamin` (`Perempuan` / `Laki-laki`).
   - **Baris Tombol Aksi Foto:**
     - Kiri (*Expanded*): Tombol putih penuh **`Ubah Foto Profil`** dengan ikon upload (`Icons.file_upload_outlined` / `Icons.upload_rounded`) — menjadi satu-satunya pemicu pemilihan foto profil melalui `ImagePicker` Galeri.
     - Kanan: Tombol *glassmorphic* transparan berborder putih **`Hapus Foto`** (nonaktif/redup jika belum ada foto aktif; menerapkan **Opsi A** seperti versi web: mereset preview ke inisial & menandai `_hapusFoto = true`, penghapusan fisik di DB/storage dilakukan saat *Simpan Perubahan* dikonfirmasi).
   - **Catatan Foto:** `Foto profil orang tua (bukan foto balita). JPG/PNG/WEBP, maks. 2 MB.`

4. **Section 3 — Card 1: Informasi Identitas & Kontak:**
   - Kartu putih (`borderRadius: 20`, border `AppColors.border`, bayangan lembut).
   - **Header Card:** Kotak header bernuansa krem lembut dengan ikon kotak pink (`Icons.badge_outlined`), judul `Informasi Identitas & Kontak`, dan subjudul `Pastikan data sesuai KTP dan nomor aktif.`
   - **4 Field Editable:**
     1. `Nama Lengkap Orang Tua *` — prefix `Icons.person_outline_rounded`, helper `Sesuai KTP / Kartu Keluarga resmi.`
     2. `NIK (Nomor Induk Kependudukan) *` — badge penghitung di kanan atas label **`16/16 Digit`** (hijau bila tepat 16 digit, netral/amber bila belum 16), prefix `Icons.fingerprint_rounded`, input angka maks 16 digit, helper `16 digit angka resmi kependudukan Indonesia.`
     3. `Email *` — prefix `Icons.mail_outline_rounded`, `keyboardType: TextInputType.emailAddress`, helper `Untuk notifikasi hasil KMS & buletin posyandu.`
     4. `No. HP / WhatsApp *` — prefix `Icons.phone_outlined`, input angka 8–13 digit, helper `8–13 digit aktif untuk koordinasi jadwal Posyandu.`
   - **Kotak Info Domisili (Read-Only — sesuai mockup mobile):** Kotak krem lembut dengan ikon pin hijau bertuliskan: `Domisili aktif: Posyandu Terpadu Prevanta. Hubungi kader Posyandu apabila terdapat perubahan domisili.`

5. **Section 4 — Card 2: Ubah Kata Sandi:**
   - **Header Card:** Kotak ikon pink (`Icons.lock_outline_rounded`), judul `Ubah Kata Sandi`, subjudul `Opsional — Isi hanya jika ingin mengganti sandi.`
   - **Banner Peringatan Amber:** Latar `AnakkuColors.amberSoft` (`#FFFBEA`), border `AnakkuColors.amberBorder`, ikon info + `Biarkan kosong jika Anda tidak ingin mengubah kata sandi saat ini.`
   - **2 Field Editable Opsional:**
     1. `Kata Sandi Baru` — prefix gembok, suffix *toggle show/hide*, hint `Minimal 8 karakter`, helper `Gunakan kombinasi huruf, angka, dan simbol.`
     2. `Konfirmasi Kata Sandi Baru` — prefix perisai, suffix *toggle show/hide*, hint `Ulangi kata sandi baru`, helper `Pastikan sama dengan kata sandi baru.`

6. **Section 5 — Baris Tombol Aksi (`Batal` & `Simpan Perubahan`):**
   - Kiri (flex 2): Tombol netral krem `Batal` — me-*reset* penuh seluruh input form, kata sandi, preview foto lokal, error validasi, dan flag `_hapusFoto = false` kembali ke data awal yang terakhir dimuat dari server.
   - Kanan (flex 3): Tombol utama bernuansa wine/raspberry (`AppColors.primaryDark`) dengan ikon `Icons.check_circle_outline_rounded` bertuliskan `Simpan Perubahan` — memvalidasi form lokal terlebih dahulu, lalu membuka **Pop-up Dialog Konfirmasi Simpan Perubahan (Versi Kompak Mobile)**.

7. **Section 6 — Pop-up Dialog Konfirmasi Simpan Perubahan *(Adaptasi Kompak Mobile dari Versi Web)*:**

   ![Referensi Pop-up Konfirmasi Simpan Website yang Disesuaikan Proporsinya untuk Mobile](C:/Users/Ahmad Naufal/.gemini/antigravity/brain/4bad04ec-0bac-486d-bf01-01544c94f645/.user_uploaded/media_1795365616187_aceeb73b.png)

   Mengikuti gaya visual pop-up website, namun diperkecil dan dipadatkan agar proporsional serta bebas *overflow* di layar HP (`360dp+`):
   - **Dimensi Dialog:** `Dialog` / `AlertDialog` putih `borderRadius: 20`, `insetPadding: EdgeInsets.symmetric(horizontal: 24)`, `ConstrainedBox(maxWidth: 330)`, padding konten `EdgeInsets.fromLTRB(20, 22, 20, 18)`.
   - **Ikon Atas:** Kotak rounded `48×48` (`borderRadius: 14`), latar `AppColors.primaryLight` (`#FCEEF2`), ikon `Icons.check_circle_rounded` ukuran `26px` warna `AppColors.primaryDark`.
   - **Judul:** `Simpan Perubahan Profil?` (`16sp`, `FontWeight.w700`, `AppColors.textDark`, rata tengah).
   - **Deskripsi Ringkas:** `Pastikan data identitas, kontak, foto profil, dan kata sandi Anda sudah sesuai.` (`12.5sp`, `height: 1.45`, `AppColors.textBody`, rata tengah).
   - **Tombol Aksi (1 Baris Sejajar, tinggi `42px`, `borderRadius: 10`, gap `10px`):**
     - Kiri (`Expanded`): **`Periksa Lagi`** — latar krem hangat `#EFEAE3`, teks `13sp` `w600` `AppColors.textDark`.
     - Kanan (`Expanded`): **`Ya, Simpan`** — latar `AppColors.primaryDark` (`#B02A5A`), teks putih `13sp` `w700`.

8. **Section 7 — Tombol Keluar Akun:**
   - Tombol *full-width* berlatar pink sangat lembut (`AppColors.redTint #FDECEF`), border `AppColors.redBorder`, teks & ikon `Icons.logout_rounded` berwarna `AppColors.primaryDark`.
   - Saat ditekan, membuka **Dialog Konfirmasi Keluar Akun** (komponen seragam dengan pop-up logout `PrevantaAppBar`, lengkap dengan foto profil / inisial) → memanggil `AuthService().logout()` (menghapus token Sanctum di server + membersihkan `SharedPreferences`) → mengarahkan ke `AppRoutes.login` dengan `pushNamedAndRemoveUntil`.
   - Tombol *Keluar Akun* lama di bagian bawah halaman Edukasi ([edukasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/edukasi.dart#L139-L141)) **dihapus** agar aksi keluar akun rapi dan terpusat.

9. **Section 8 — Bottom Navigation Bar 4 Tab ([bottom_nav_orangTua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/bottom_nav_orangTua.dart)):**
   - Diperluas dari 3 tab menjadi **4 tab**:
     - `0`: **Dashboard** (`AppRoutes.ortuAnakku`)
     - `1`: **Riwayat** (`AppRoutes.ortuRiwayat`)
     - `2`: **Edukasi** (`AppRoutes.ortuEdukasi`)
     - `3`: **Profil** (`AppRoutes.ortuProfil`) — aktif dengan kapsul pink lembut (`AnakkuColors.primarySoft`) dan ikon/teks `AnakkuColors.primaryDark`.

---

### 1.3. Pemetaan Komponen Editable (6 Field) vs Read-Only

| No | Komponen pada Desain Mobile | Status | Target Kolom DB (Laravel) | Keterangan |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **Nama Lengkap Orang Tua** | **Editable (1/6)** | `users.nama` | Wajib diisi, maks 100 karakter |
| 2 | **NIK (Nomor Induk Kependudukan)** | **Editable (2/6)** | `orang_tua.nik` | Wajib diisi, tepat 16 digit angka, unik |
| 3 | **Email** | **Editable (3/6)** | `users.email` | Wajib diisi, format email valid, unik |
| 4 | **No. HP / WhatsApp** | **Editable (4/6)** | `users.no_hp` | Wajib diisi, 8–13 digit angka |
| 5 | **Foto Profil Orang Tua** (Ubah & Hapus) | **Editable (5/6)** | `orang_tua.foto_profil` | Opsional, JPG/JPEG/PNG/WEBP, maks 2 MB |
| 6 | **Kata Sandi Baru & Konfirmasi** | **Editable (6/6)** | `users.password` | Opsional (hanya di-update jika diisi) |
| 7 | Badge `★ PROFIL ORANG TUA` | **Read-Only** | Statis / Role `orang_tua` | Satu-satunya badge atas pada Hero Card |
| 8 | Nama, NIK, Centang Verifikasi di Hero Card | **Read-Only** | `users.nama`, `orang_tua.nik` | Otomatis ikut terbarui setelah simpan berhasil |
| 9 | Pill Hubungan (`Orang Tua / Wali` / `Wali`) | **Read-Only** | `orang_tua.hubungan_dengan_balita` | Tidak dapat diubah dari form profil |
| 10 | Pill Jenis Kelamin (`Perempuan` / `Laki-laki`) | **Read-Only** | `orang_tua.jenis_kelamin` | `P` → Perempuan, `L` → Laki-laki |
| 11 | Info Posyandu (`Posyandu RW 03` & `Posyandu Terpadu Prevanta`) | **Read-Only** | Statis sesuai mockup mobile | Hanya teks informasi, perubahan via kader |

---

### 1.4. Pemetaan Token Warna & Tipografi (`prevanta_mobile`)

| Elemen UI | Token / Kode Warna Existing | File Sumber |
| :--- | :--- | :--- |
| Background Halaman | `AnakkuColors.background` (`#FAF7F2`) / `AppColors.background` (`#FBF9F6`) | [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L12) |
| Hero Card Multi-Stop Gradient | `heroGradientStart` (`#6E142F`) → `heroGradientMid` (`#9E234F`) → `heroGradientEnd` (`#D63A5C`) | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L18-L20) |
| Aksen Bintang Hero | `AppColors.heroGold` (`#FFD700`) | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L21) |
| Surface Kartu & Input | `AppColors.card` (`#FFFFFF`) & isi field krem `#F8F5F0` | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L28) |
| Teks Utama / Sekunder / Hint | `AnakkuColors.textDark` (`#1E1B1C`), `AppColors.textBody` (`#6B6259`), `AnakkuColors.textMuted` (`#7C7678`) | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L33-L36) |
| Border Kartu & Input | `AppColors.border` (`#ECE3D8`) | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L41) |
| Tombol Simpan & Aksen Utama | `AppColors.primaryDark` (`#B02A5A`) & `AppColors.primaryStrong` (`#D63A5C`) | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L9-L12) |
| Badge `16/16 Digit` & Verified | `AnakkuColors.green` (`#2E9E5B`), `AnakkuColors.greenSoft` (`#EFFAF3`), `AnakkuColors.greenBorder` | [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L23-L26) |
| Info Box Kata Sandi | `AnakkuColors.amber` (`#B45309`), `AnakkuColors.amberSoft` (`#FFFBEA`), `AnakkuColors.amberBorder` | [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L28-L30) |
| Tombol Keluar Akun | `AppColors.redTint` (`#FDECEF`), `AppColors.redBorder` (`#F7CBD4`), `AppColors.primaryDark` | [app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart#L60-L62) |
| Font Family | `GoogleFonts.poppins()` (`AppTextStyles`) | [app_text_styles.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_text_styles.dart#L7) |

---

## 2. Arsitektur Backend API (`prevanta`) & Sinkronisasi Web–Mobile

### 2.1. Audit Kondisi Proyek Laravel Saat Ini

- **Sudah tersedia (dari fitur Profil Web):**
  - Migrasi kolom `orang_tua.foto_profil` ([2026_11_19_000001_add_foto_profil_to_orang_tua_table.php](file:///d:/laragon/www/prevanta/database/migrations/2026_11_19_000001_add_foto_profil_to_orang_tua_table.php)).
  - Model [OrangTua.php](file:///d:/laragon/www/prevanta/app/Models/OrangTua.php) dengan `'foto_profil'` pada `$fillable` dan accessor `fotoProfilUrl()`.
  - FormRequest [UpdateProfilOrangTuaRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/OrangTua/UpdateProfilOrangTuaRequest.php) yang memvalidasi 6 field + `hapus_foto` lengkap dengan pesan error Bahasa Indonesia (dapat langsung di-*reuse* oleh API Controller karena Laravel otomatis merespons JSON `422` saat header `Accept: application/json` dikirim).
- **Wajib ditambahkan untuk Mobile:**
  1. Menambahkan `protected $appends = ['foto_profil_url'];` di [app/Models/OrangTua.php](file:///d:/laragon/www/prevanta/app/Models/OrangTua.php) agar `/api/login`, `/api/me`, dan `/api/ortu/profil` langsung menyertakan `foto_profil_url` di JSON.
  2. Membuat `app/Http/Controllers/Api/ProfilOrangTuaController.php` (`show` & `update`).
  3. Mendaftarkan route API profil di [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php#L117-L144) pada grup `orangtua` dan alias `ortu`.

### 2.2. Catatan Teknis Kritis: Upload Multipart Menggunakan `POST`

> [!WARNING]
> Pada PHP/Laravel, HTTP `PUT` dengan `Content-Type: multipart/form-data` **tidak mengisi `$_FILES` secara native**. Oleh karena itu, endpoint update profil mobile menggunakan **`POST /api/ortu/profil`** (dan alias `POST /api/orangtua/profil`) agar `http.MultipartRequest('POST', ...)` dari Flutter bekerja 100% stabil untuk unggah file foto maupun update teks/hapus foto.

### 2.3. Kontrak Endpoint REST API

Semua endpoint dilindungi middleware `['auth:sanctum', 'role:orang_tua']` dan mengambil user aktif dari `$request->user()` (anti-IDOR).

| Method | Endpoint Utama (dan Alias) | Controller Method | Fungsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/ortu/profil` *(alias `/api/orangtua/profil`)* | `Api\ProfilOrangTuaController@show` | Mengambil data profil terkini user + relasi `orang_tua` |
| `POST` | `/api/ortu/profil` *(alias `/api/orangtua/profil`)* | `Api\ProfilOrangTuaController@update` | Memperbarui 6 field profil (mendukung `multipart/form-data` untuk foto & `hapus_foto`) |

#### Payload Request (`POST /api/ortu/profil` — `multipart/form-data`)
- **Headers:** `Authorization: Bearer <token>`, `Accept: application/json`
- **Fields:** `nama`, `nik`, `email`, `no_hp`, `hapus_foto` (`"0"` atau `"1"`), serta opsional `password` & `password_confirmation` (hanya dikirim bila user mengisi kolom sandi).
- **File (opsional):** `foto_profil` (JPG/JPEG/PNG/WEBP, maks 2 MB).

#### Contoh Response Sukses (`200 OK`)
```json
{
  "success": true,
  "message": "Profil orang tua berhasil diperbarui.",
  "data": {
    "user": {
      "id": 12,
      "nama": "Siti Aisyah, S.Pd.",
      "email": "orangtua@gmail.com",
      "no_hp": "081234567891",
      "role": "orang_tua",
      "orang_tua": {
        "id": 5,
        "users_id": 12,
        "nik": "3512015203900001",
        "hubungan_dengan_balita": "orangtua",
        "jenis_kelamin": "P",
        "foto_profil": "profil-orangtua/hash123.jpg",
        "foto_profil_url": "http://127.0.0.1:8000/storage/profil-orangtua/hash123.jpg"
      }
    }
  }
}
```

### 2.4. Alur Data End-to-End (Sequence Diagram)

```mermaid
sequenceDiagram
    actor User as Orang Tua (Flutter)
    participant Screen as ProfilOrangTuaScreen
    participant Service as ProfilOrangTuaService
    participant Auth as AuthService + SharedPrefs
    participant API as Laravel API (/api/ortu/profil)
    participant DB as MySQL (users & orang_tua)
    participant Disk as Storage (disk: public)

    User->>Screen: Buka Tab Profil (BottomNav Index 3)
    Screen->>Service: fetchProfil()
    Service->>API: GET /api/ortu/profil (Bearer Token)
    API-->>Service: 200 OK { data.user (+ orang_tua) }
    Service->>Auth: updateCurrentUser(user)
    Service-->>Screen: Populate Hero Card & Form

    User->>Screen: Edit data / Ubah Foto Profil / Hapus Foto -> Simpan Perubahan
    Screen->>Screen: Validasi Form + Ekstensi & Ukuran <= 2 MB
    Screen->>User: Tampilkan Dialog Konfirmasi Simpan (Kompak Mobile)
    User->>Screen: Tap "Ya, Simpan"
    Screen->>Service: updateProfil(payload, imageFile, hapusFoto)
    Service->>API: POST /api/ortu/profil (Multipart/Form-Data)
    API->>API: Validasi via UpdateProfilOrangTuaRequest
    opt Ada file foto_profil baru
        API->>Disk: store('profil-orangtua', 'public')
    end
    API->>DB: DB::transaction (update users + updateOrCreate orang_tua)
    opt Transaksi sukses & ada foto lama diganti/dihapus
        API->>Disk: delete($oldPhotoPath)
    end
    API-->>Service: 200 OK { data.user terbaru }
    Service->>Auth: updateCurrentUser(updatedUser)
    Service-->>Screen: Refresh Hero Card, Form, PrevantaAppBar & Pop-up Logout + SnackBar Sukses
```

---

## 3. Arsitektur Flutter (`prevanta_mobile`), Validasi, & Integrasi

### 3.1. Dependensi `pubspec.yaml` (Tanpa Tambah Package Baru)
Berdasarkan [pubspec.yaml](file:///d:/laragon/www/prevanta_mobile/pubspec.yaml#L30-L43), seluruh paket yang diperlukan sudah terpasang: `http: ^1.6.0`, `image_picker: ^1.2.4`, `shared_preferences: ^2.3.2`, dan `google_fonts: ^6.2.1`.

### 3.2. Resolusi URL Foto Storage untuk Android Emulator & HP Fisik
> [!TIP]
> Accessor `asset('storage/...')` Laravel sering mengembalikan host `127.0.0.1` / `localhost` yang tidak dapat diakses Android Emulator (`10.0.2.2`) atau HP fisik (IP Wi-Fi).  
> Solusinya: tambahkan helper terpusat `ApiConfig.resolveStorageUrl(String? rawPathOrUrl)` di [api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) yang menyusun `<scheme>://<host>:<port>/storage/<cleanPath>` mengikuti `ApiConfig.baseUrl` (seragam dengan pola di [edukasi_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/kader/service/edukasi_service.dart#L51-L83)).

### 3.3. Sinkronisasi Sesi & Avatar Real-Time (`AuthService`)
1. Tambahkan `fotoProfil`, `fotoProfilUrl`, dan getter `resolvedFotoProfilUrl` pada `OrangTuaModel` di [user_models.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/models/user_models.dart).
2. Tambahkan `static final ValueNotifier<UserModel?> currentUserNotifier` dan method publik `AuthService.updateCurrentUser(UserModel user)` di [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) agar pembaruan profil & foto otomatis ter-cache di `SharedPreferences` dan langsung menyegarkan avatar di `PrevantaAppBar` maupun pop-up Logout di seluruh halaman.

### 3.4. Matriks Validasi Client-Side (Flutter) & Server-Side (Laravel)

| Field | Validasi Client-Side (Flutter) | Validasi Server-Side (`UpdateProfilOrangTuaRequest`) |
| :--- | :--- | :--- |
| `nama` | Wajib diisi, trim spasi, maks 100 karakter, regex `^[a-zA-Z\s\.,'\-]+$` | `bail\|required\|string\|max:100\|regex:/^[a-zA-Z\s\.,\'\-]+$/` |
| `nik` | `FilteringTextInputFormatter.digitsOnly`, maks 16 karakter, wajib tepat 16 digit + live badge `X/16 Digit` | `bail\|required\|digits:16\|unique:orang_tua,nik,<ignore>` |
| `email` | Wajib diisi, format email valid, maks 100 karakter | `bail\|required\|string\|email\|max:100\|unique:users,email,<ignore>` |
| `no_hp` | `FilteringTextInputFormatter.digitsOnly`, maks 13 karakter, panjang 8–13 digit | `bail\|required\|digits_between:8,13` |
| `foto_profil` | Via tombol `Ubah Foto Profil` (`ImageSource.gallery`), cek ekstensi (`jpg`, `jpeg`, `png`, `webp`) & ukuran `<= 2 MB` sebelum upload | `bail\|nullable\|File::image()->types(['jpg','jpeg','png','webp'])->max('2mb')` |
| `hapus_foto` | Flag lokal `_hapusFoto` (Opsi A), dikirim `'1'` hanya jika user menekan *Hapus Foto* & tidak memilih foto baru | `nullable\|boolean` |
| `password` & `password_confirmation` | Opsional. Jika salah satu diisi: minimal 8 karakter & keduanya harus cocok | `bail\|nullable\|string\|min:8\|confirmed` |

> [!NOTE]
> Jika server mengembalikan HTTP `422`, `ProfilOrangTuaService` mem-parsing objek `errors` ke `Map<String, String>` sehingga pesan kesalahan ditampilkan tepat di bawah masing-masing field yang bermasalah sekaligus memunculkan *SnackBar* ringkasan.

---

## 4. Daftar Lengkap File yang Akan Dibuat & Diubah

### 4.1. Proyek Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [app/Models/OrangTua.php](file:///d:/laragon/www/prevanta/app/Models/OrangTua.php) | **Edit** | Menambahkan `protected $appends = ['foto_profil_url'];` agar JSON API otomatis menyertakan URL foto profil. |
| 2 | `app/Http/Controllers/Api/ProfilOrangTuaController.php` | **Baru** | Controller API dengan method `show()` (`GET`) dan `update()` (`POST`, me-*reuse* `UpdateProfilOrangTuaRequest` + `DB::transaction` + manajemen file `Storage::disk('public')` + cleanup file lama/orphan). |
| 3 | [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) | **Edit** | Mendaftarkan `GET /profil` dan `POST /profil` di dalam grup middleware `['auth:sanctum', 'role:orang_tua']` untuk prefix `orangtua` dan alias `ortu`. |
| 4 | `tests/Feature/Api/ProfilOrangTuaApiTest.php` | **Baru** | Feature test PHPUnit API Sanctum (uji `GET`, `POST` 6 field, validasi 422 unik NIK/Email, upload & hapus foto dengan `Storage::fake('public')`, proteksi role non-orang_tua). |

### 4.2. Proyek Mobile Flutter (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [lib/core/config/api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) | **Edit** | Menambahkan endpoint `ortuProfil = '$baseUrl/ortu/profil'` dan helper `resolveStorageUrl(String? rawPathOrUrl)`. |
| 2 | [lib/features/auth/models/user_models.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/models/user_models.dart) | **Edit** | Menambahkan `fotoProfil`, `fotoProfilUrl`, dan getter `resolvedFotoProfilUrl` pada `OrangTuaModel`. |
| 3 | [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Menambahkan `currentUserNotifier` (`ValueNotifier<UserModel?>`) dan method publik `updateCurrentUser(UserModel user)` untuk sinkronisasi memori & `SharedPreferences`. |
| 4 | `lib/features/orang_tua/models/profil_orang_tua_model.dart` | **Baru** | Model pembungkus respon API profil (`ProfilOrangTuaResult` berisi `success`, `message`, `user`, dan `fieldErrors`). |
| 5 | `lib/features/orang_tua/service/profil_orang_tua_service.dart` | **Baru** | Service HTTP (`fetchProfil()` via `GET` dan `updateProfil()` via `http.MultipartRequest('POST', ...)`) lengkap dengan *timeout*, error mapping `422`, dan sinkronisasi ke `AuthService`. |
| 6 | `lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart` | **Baru** | Komponen UI modular: `ProfilHeroCard` (standar `GEMINI.md`, tanpa badge ID & tanpa overlay kamera), `ProfilSectionCard`, `ProfilInputField`, `ProfilDomisiliInfoBox`, `ProfilAmberInfoBox`, dan `ProfilConfirmSaveDialog` (adaptasi kompak mobile). |
| 7 | `lib/features/orang_tua/screens/profil_orang_tua.dart` | **Baru** | Halaman utama `ProfilOrangTuaScreen`: memuat profil dari API + `RefreshIndicator`, mengelola 6 input + `Ubah Foto Profil` (Galeri) + `Hapus Foto` (Opsi A) + `16/16 Digit` badge + *toggle* sandi + reset penuh `Batal` + dialog konfirmasi `Simpan Perubahan` + tombol `Keluar Akun`. |
| 8 | [lib/app/routes/app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart) | **Edit** | Menambahkan konstanta `ortuProfil = '/ortu/profil'` dan mendaftarkan `ProfilOrangTuaScreen` pada map `routes`. |
| 9 | [lib/features/orang_tua/widgets/bottom_nav_orangTua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/bottom_nav_orangTua.dart) | **Edit** | Memperluas bottom navigation bar dari 3 tab menjadi **4 tab** (`Dashboard`, `Riwayat`, `Edukasi`, `Profil`). |
| 10 | [lib/features/orang_tua/widgets/anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart) | **Edit** | Mempertahankan 100% desain & struktur `PrevantaAppBar` eksisting (tanpa ubah logo, ikon lonceng, maupun layout), hanya memperbarui isi lingkaran avatar `34×34` di header dan avatar `60×60` di pop-up `_showLogoutDialog` agar menampilkan foto profil dari `AuthService.currentUserNotifier` (fallback inisial), serta mengekspor helper dialog logout agar bisa dipakai ulang oleh tombol `Keluar Akun` di halaman Profil. |
| 11 | [lib/features/orang_tua/screens/anakku.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart), [riwayat.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/riwayat.dart), [kms_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/kms_screen.dart) | **Edit** | Menambahkan penanganan tab indeks `3` → `AppRoutes.ortuProfil` pada `BottomNav.onTap`. |
| 12 | [lib/features/orang_tua/screens/edukasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/edukasi.dart) | **Edit** | Menambahkan penanganan tab indeks `3` → `AppRoutes.ortuProfil` pada `BottomNav.onTap` serta **menghapus tombol `_buildLogoutButton()`** di bagian bawah halaman Edukasi. |

---

## 5. Task Board (Urutan Pengerjaan Step-by-Step untuk Tahap 5)

Pada **Tahap 5**, panduan kode siap tempel (*manual copy-paste*) akan diberikan secara bertahap per fase:

### Fase 1: Backend API Laravel (`prevanta`)
- [ ] **Step 1.1:** Tambahkan `$appends = ['foto_profil_url']` pada [app/Models/OrangTua.php](file:///d:/laragon/www/prevanta/app/Models/OrangTua.php).
- [ ] **Step 1.2:** Buat controller `app/Http/Controllers/Api/ProfilOrangTuaController.php` (`show` & `update`).
- [ ] **Step 1.3:** Daftarkan route `GET/POST /profil` di [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) (prefix `orangtua` & alias `ortu`).
- [ ] **Step 1.4:** Buat & jalankan feature test `tests/Feature/Api/ProfilOrangTuaApiTest.php` (`php artisan test --compact --filter=ProfilOrangTuaApiTest` dan `vendor/bin/pint --dirty`).

### Fase 2: Konfigurasi API, Model User, & Session Sync (`prevanta_mobile`)
- [ ] **Step 2.1:** Perbarui [lib/core/config/api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) (`ortuProfil` & `resolveStorageUrl`).
- [ ] **Step 2.2:** Perbarui `OrangTuaModel` di [lib/features/auth/models/user_models.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/models/user_models.dart) (`fotoProfil`, `fotoProfilUrl`, `resolvedFotoProfilUrl`).
- [ ] **Step 2.3:** Perbarui [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) (`currentUserNotifier` & `updateCurrentUser`).

### Fase 3: Model & Service Profil Orang Tua (`prevanta_mobile`)
- [ ] **Step 3.1:** Buat `lib/features/orang_tua/models/profil_orang_tua_model.dart`.
- [ ] **Step 3.2:** Buat `lib/features/orang_tua/service/profil_orang_tua_service.dart` (`fetchProfil` & `updateProfil` multipart).

### Fase 4: Komponen Widget Modular UI (`prevanta_mobile`)
- [ ] **Step 4.1:** Buat `lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart` berisi Hero Card (standar `GEMINI.md`, tanpa badge ID & tanpa ikon kamera overlay), Card Identitas, Card Sandi, Input Field khusus, dan Dialog Konfirmasi Simpan versi kompak mobile.

### Fase 5: Layar Utama Halaman Profil Orang Tua (`prevanta_mobile`)
- [ ] **Step 5.1:** Buat `lib/features/orang_tua/screens/profil_orang_tua.dart` lengkap dengan form validation, NIK counter `16/16 Digit`, pemilihan foto via tombol `Ubah Foto Profil` (Galeri + *live preview*), `Hapus Foto` (Opsi A), `Batal` (reset penuh), dialog konfirmasi `Simpan Perubahan`, dan tombol `Keluar Akun`.

### Fase 6: Integrasi Navigasi 4-Tab, AppBar & Pop-up Logout Berfoto, & Verifikasi
- [ ] **Step 6.1:** Daftarkan `AppRoutes.ortuProfil` di [lib/app/routes/app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart).
- [ ] **Step 6.2:** Perbarui [lib/features/orang_tua/widgets/bottom_nav_orangTua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/bottom_nav_orangTua.dart) menjadi 4 tab.
- [ ] **Step 6.3:** Pada [lib/features/orang_tua/widgets/anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart), pertahankan 100% desain/struktur `PrevantaAppBar` eksisting dan hanya tambahkan dukungan render foto profil asli di dalam lingkaran avatar header (`34×34`) & pop-up `_showLogoutDialog` (`60×60`) dengan fallback inisial (tap avatar tetap membuka pop-up logout).
- [ ] **Step 6.4:** Perbarui `onTap` BottomNav pada `anakku.dart`, `riwayat.dart`, `kms_screen.dart`, dan `edukasi.dart` (sekaligus hapus tombol `_buildLogoutButton()` pada `edukasi.dart`).
- [ ] **Step 6.5:** Verifikasi akhir: `flutter analyze` tanpa error + uji manual end-to-end (ubah 6 field, unggah & hapus foto, cek sinkronisasi foto di `PrevantaAppBar`, pop-up Logout, seluruh tab, serta website Laravel, lalu uji logout & login ulang).

---

## 6. Keputusan Klarifikasi Tahap 4 (Terkunci / Disetujui)

1. **Badge `ID: ORG-3512` pada Hero Card (Terkunci: Dihapus):**
   Bagian atas Hero Card hanya menampilkan 1 badge kapsul **`★ PROFIL ORANG TUA`** sesuai mockup terbaru.
2. **Desain Header (`PrevantaAppBar`), Tap Avatar, & Penyesuaian Foto Profil (Terkunci):**
   - **Desain Header Tidak Diubah:** Halaman Profil langsung memakai ulang `PrevantaAppBar` eksisting agar 100% seragam dengan halaman *Dashboard*, *Riwayat*, *Edukasi*, dan *KMS* (logo polos `assets/images/logo.png`, ikon lonceng polos tanpa lingkaran putih, struktur & jarak tetap).
   - **Tap Avatar & Foto Profil:** Ketukan pada avatar pojok kanan atas **tetap membuka pop-up dialog Logout**. Baik avatar kecil (`34×34`) di `PrevantaAppBar` maupun avatar besar (`60×60`) di dalam pop-up Logout disesuaikan isinya agar menampilkan **foto profil orang tua** jika tersedia (fallback ke inisial huruf bila belum ada foto).
3. **Tombol "Keluar Akun" di Halaman Edukasi (Terkunci: Dihapus):**
   Tombol `_buildLogoutButton()` di bagian bawah [edukasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/edukasi.dart#L198-L233) dihapus agar fitur keluar akun terpusat pada tombol **Keluar Akun** di halaman Profil dan pop-up avatar `PrevantaAppBar`.
4. **Label Lokasi Posyandu (Terkunci: Sesuai Mockup Mobile):**
   Hero Card menampilkan **`Terdaftar di Posyandu RW 03`** dan kotak info domisili menampilkan **`Domisili aktif: Posyandu Terpadu Prevanta. Hubungi kader Posyandu apabila terdapat perubahan domisili.`**
5. **Pemicu Ubah Foto Profil (Terkunci: Tombol `Ubah Foto Profil`):**
   Ikon kamera overlay pada avatar dihapus sesuai desain terbaru. Penggantian foto dipicu melalui tombol putih **`Ubah Foto Profil`** menggunakan `ImagePicker` Galeri dengan validasi format (`JPG/JPEG/PNG/WEBP`) dan ukuran maks `2 MB`.
6. **Konsistensi Perilaku Web + Adaptasi Pop-up Konfirmasi Mobile (Terkunci):**
   - **Hapus Foto (Opsi A):** Mereset preview foto di layar ke inisial dan menandai `hapus_foto = 1`; penghapusan fisik di DB & storage dijalankan saat *Simpan Perubahan* dikonfirmasi.
   - **Batal:** Me-*reset* penuh seluruh input form, kata sandi, preview foto baru, dan flag `hapus_foto` kembali ke data awal.
   - **Pop-up Konfirmasi Simpan Perubahan:** Mengikuti model & tema warna pop-up website, tetapi ukuran dialog (`maxWidth: 330`), ukuran ikon (`48×48`), teks deskripsi, dan label tombol (**`Periksa Lagi`** & **`Ya, Simpan`**) disesuaikan agar ringkas dan proporsional di layar mobile.
   - **Dokumen Resmi Mobile:** Disimpan permanen pada [Planning Profil Orang Tua Mobile version 1.0.md](file:///d:/laragon/www/prevanta_mobile/docs/Planning%20Profil%20Orang%20Tua%20Mobile%20version%201.0.md).
