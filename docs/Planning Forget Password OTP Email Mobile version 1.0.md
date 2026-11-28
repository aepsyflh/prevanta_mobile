# Planning & Spesifikasi Teknis: Fitur Lupa Kata Sandi (Forget Password) OTP Email Mobile (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0`  
> Dokumen ini merupakan spesifikasi teknis resmi untuk pengembangan fitur **Lupa Kata Sandi berbasis OTP Email versi Mobile (`prevanta_mobile` — Flutter)** beserta lapisan **REST API pada backend (`prevanta` — Laravel)**, diselaraskan 100% dengan implementasi versi Website pada [Planning Forget Password OTP Email version 1.0.md](file:///d:/laragon/www/prevanta/docs/Planning%20Forget%20Password%20OTP%20Email%20version%201.0.md) serta pembaruan peringatan durasi tunggu (*rate limit*) terbaru di [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php).  
> Tidak ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

---

## 1. Audit Kondisi Kode Saat Ini (Backend Laravel & Mobile Flutter)

### 1.1. Status Backend Laravel (`d:\laragon\www\prevanta`)
Inti bisnis fitur OTP Email sudah selesai dibangun dan di-merge dari versi Website, namun lapisan **REST API** untuk Mobile belum dibuat:

| Komponen Backend | Status Saat Ini | Catatan Teknis |
| :--- | :--- | :--- |
| Tabel `password_reset_otps` & Model `PasswordResetOtp` | **Sudah Siap** | Hash `bcrypt` OTP 6 digit, `attempts` (maks 5), `expires_at` (10 mnt), `reset_token_hash` SHA-256 (15 mnt), `used_at`, `invalidated_at`, dan `Prunable` (>24 jam). |
| [PasswordResetOtpService.php](file:///d:/laragon/www/prevanta/app/Services/PasswordResetOtpService.php) | **Sudah Siap** | *Shared Service* stateless (`requestOtp`, `verifyOtp`, `resetPassword`, `maskEmail`, `getRemainingCooldownSeconds`). Otomatis mencabut seluruh token Sanctum (`$user->tokens()->delete()`) & sesi web saat reset berhasil. |
| `PasswordResetOtpMail` + Gmail SMTP | **Sudah Siap** | Template HTML + plain-text `Prevanta - Posyandu Jambu 77`, pengiriman sinkron via Gmail SMTP + App Password. |
| [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php) | **Sudah Siap** | 3 `RateLimiter` (`password-otp-request`, `password-otp-verify`, `password-otp-reset`) **sudah mendukung JSON `429`** lengkap dengan `data.retry_after_seconds` dan format pesan tunggu dalam **detik / menit / jam** (`formatRetryAfter()`). |
| FormRequest ([VerifyPasswordOtpRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/Auth/VerifyPasswordOtpRequest.php) & [ResetPasswordWithOtpRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/Auth/ResetPasswordWithOtpRequest.php)) | **Perlu Turunan API** | Pada versi Web, kolom `email` dan `reset_token` memakai rule `sometimes` karena diambil dari Laravel Session. Untuk REST API (stateless), keduanya **harus `required`** agar tidak lolos bila klien lupa mengirimkannya. |
| Controller API & Route ([routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php)) | **Belum Ada** | Saat ini [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php#L36-L40) baru memiliki `POST /api/login` dan `POST /api/register`. Perlu menambahkan 3 endpoint publik `/api/forgot-password/...` beserta `Api\PasswordResetOtpController` dan Feature Test PHPUnit. |

### 1.2. Status Aplikasi Mobile Flutter (`d:\laragon\www\prevanta_mobile`)
1. **Halaman Login ([login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart#L696-L702)):** Belum memiliki tautan `Lupa kata sandi?` di bawah input kata sandi.
2. **Konfigurasi Endpoint ([api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart#L18-L23)):** Baru memiliki `login`, `register`, `logout`, `me`. Belum mendaftarkan 3 endpoint forgot password.
3. **Service & Model Auth ([auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart), [user_models.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/models/user_models.dart)):** Belum memiliki method pemanggilan API OTP maupun model respons terstruktur (`retry_after_seconds`, `cooldown_remaining_seconds`, `remaining_attempts`, `reset_token`, `fieldErrors`).
4. **Routing ([app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart), [app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart)):** Baru memiliki route `splash` dan `login` untuk modul auth; belum memiliki route 3 langkah lupa kata sandi.
5. **Penanganan Sesi Tercabut ([auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart#L192-L220)):** Saat `resetPassword()` di server mencabut semua token Sanctum user, `AuthService.getProfile()` di perangkat lain saat ini hanya mengembalikan `null` pada `401 Unauthorized` tanpa membersihkan sesi lokal (`clearSession()`). Akan disempurnakan agar perangkat lama otomatis bersih dari sesi tidak valid.
6. **Aset Validator Siap Pakai ([orang_tua_validators.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/utils/orang_tua_validators.dart)):** Sudah tersedia `validateEmail`, `normalizeEmail`, `validateRegisterPassword` (8–64 karakter), dan `validateRegisterPasswordConfirmation` sehingga tinggal ditambahkan `validateOtp` (6 digit angka) & utilitas format waktu tunggu.

---

## 2. Alur End-to-End & Desain Antarmuka Mobile (3 Langkah)

### 2.1. Diagram Alur Lengkap Mobile ↔ Laravel API

```mermaid
flowchart TD
    Login["LoginPage (/login)\nTap 'Lupa kata sandi?'"] --> Step1["Langkah 1: Input Email\nForgotPasswordEmailScreen\n(/forgot-password)"]

    Step1 --> Val1{"Validasi Client:\nEmail valid & <= 100 char"}
    Val1 -- "Gagal" --> Inline1["Error merah inline di field Email"]
    Val1 -- "Lolos" --> ApiReq["POST /api/forgot-password/request-otp\n{ email }"]

    ApiReq -- "404 Not Found" --> ErrNotFound["Error inline:\n'Email Tidak Terdaftar.\nSilahkan Coba Masukkan Email yang benar.'"]
    ApiReq -- "429 Cooldown (60 dtk)" --> ErrCooldown["Banner Amber + Live Countdown detik\n+ Tombol cepat 'Sudah punya kode OTP? Masukkan di sini'"]
    ApiReq -- "429 Rate Limit (Jam)" --> ErrRateLimit["Banner Amber Warning Durasi\n(mis. 'coba lagi dalam 58 menit' / '1 jam')\n+ Live Countdown dari retry_after_seconds"]
    ApiReq -- "503 / Network Error" --> ErrNet1["Banner Merah gagal koneksi / SMTP\n(User dapat coba lagi)"]
    ApiReq -- "200 OK (sent)" --> Step2["Langkah 2: Verifikasi 6 Digit OTP\nForgotPasswordOtpScreen\n(/forgot-password/verify-otp)"]

    Step2 --> Resend["Tombol Kirim Ulang OTP\n(Terkunci 60 dtk dgn countdown berbasis DateTime\n+ WidgetsBindingObserver saat balik dari Gmail)"]
    Resend --> ApiResend["POST /api/forgot-password/request-otp\n{ email, is_resend: true }"]
    ApiResend -- "200 OK" --> ResetTimer["Reset countdown 60 dtk\n+ Kosongkan 6 kotak OTP\n+ Banner hijau OTP baru terkirim"]
    ApiResend -- "429 Rate Limit / Cooldown" --> ErrResendRL["Banner Amber durasi tunggu (detik/menit/jam)\n+ Kunci tombol sesuai retry_after_seconds"]

    Step2 --> Val2{"6 Digit Angka Terisi?"}
    Val2 -- "Belum" --> Inline2["Peringatan: masukkan 6 digit kode OTP"]
    Val2 -- "Sudah" --> ApiVer["POST /api/forgot-password/verify-otp\n{ email, otp }"]

    ApiVer -- "422 mismatch" --> ErrMismatch["Banner Merah + goyangkan/kosongkan kotak\n'Kode OTP tidak sesuai. Sisa percobaan: X kali.'"]
    ApiVer -- "422 expired / locked / invalid" --> ErrLocked["Banner Merah + fokuskan user ke\ntombol 'Kirim Ulang Kode OTP'"]
    ApiVer -- "429 Rate Limit" --> ErrVerRL["Banner Amber durasi tunggu (menit)"]
    ApiVer -- "200 OK (verified + reset_token)" --> Step3["Langkah 3: Buat Kata Sandi Baru\nForgotPasswordResetScreen\n(/forgot-password/reset-password)"]

    Step3 --> Val3{"Validasi Client:\nSandi 8-64 char & Konfirmasi cocok\n(Password TIDAK di-trim)"}
    Val3 -- "Gagal" --> Inline3["Error merah inline pada field kata sandi"]
    Val3 -- "Lolos" --> ApiReset["POST /api/forgot-password/reset-password\n{ email, reset_token, password, password_confirmation }"]

    ApiReset -- "410 / invalid_token" --> BackStep1["Dialog sesi reset kedaluwarsa\n-> Kembali ke Langkah 1 (Input Email)"]
    ApiReset -- "422 / 429" --> ErrReset["Mapping error inline / Banner durasi tunggu"]
    ApiReset -- "200 OK (reset)" --> BackLogin["Navigasi kembali ke LoginPage\n(hapus stack reset)\n+ Prefill email + SnackBar Sukses Hijau"]
```

### 2.2. Konsistensi Tema Visual Prevanta Mobile ([app_colors.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/constants/app_colors.dart) & [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart))

Alih-alih meniru mentah-mentah kartu maroon gelap versi desktop web, seluruh layar Lupa Kata Sandi Mobile memakai **bahasa desain asli `LoginPage` Prevanta Mobile** agar transisi dari halaman Masuk terasa menyatu (*seamless*):

| Elemen UI | Token Warna / Gaya (`prevanta_mobile`) | Keterangan |
| :--- | :--- | :--- |
| **Latar Header Atas** | `AppColors.freshPinkGradient` (`#C7365F` → `#E2536F` → `#F27B93`) | Dilengkapi ornamen lingkaran transparan lembut (selaras [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart#L195-L200) & [splash_screen.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/splash_screen.dart#L198-L200)). |
| **Badge Indikator Langkah** | Glassmorphic pill (`Colors.white.withValues(alpha: 0.16)`, border `0.28`) | Bertuliskan `Langkah 1 dari 3`, `Langkah 2 dari 3`, `Langkah 3 dari 3` + ikon langkah kecil. |
| **Kontainer Form (Bottom Sheet)** | `#FFF7F8` (*warm blush off-white*), `BorderRadius.vertical(top: Radius.circular(34))` | Identik dengan [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart#L489-L501), di dalam `SafeArea` + `SingleChildScrollView` agar bebas overflow saat keyboard muncul. |
| **Input Field & Kotak OTP** | Fill `Colors.white`, border default `#E5DDD5` (`1.1px`), fokus `AppColors.primary` (`1.8px`), error `AppColors.red` (`1.4px`), `borderRadius: 14` | Konsisten 100% dengan input Email & Kata Sandi di [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart#L540-L585). |
| **Tombol Aksi Utama (CTA)** | Gradien `AppColors.primary` → `AppColors.primaryStrong`, tinggi `52px`, `borderRadius: 26`, glow shadow pink | Identik dengan tombol `Masuk` di [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart#L700-L762). |
| **Banner Status Sukses** | Bg `AppColors.greenTint` (`#E8F6EE`), border `AppColors.greenBorder`, teks & ikon `AppColors.greenDark` | Untuk konfirmasi OTP terkirim, OTP valid, dan flash sukses di Login. |
| **Banner Peringatan Cooldown / Rate Limit** | Bg `AppColors.amberTint` (`#FBF1DE`), border `AppColors.amberBorder`, teks & ikon `AppColors.amber` | Menampilkan pesan tunggu dalam **detik / menit / jam** secara jelas dan menonaktifkan aksi spam. |
| **Banner Error** | Bg `AppColors.redTint` (`#FDECEF`), border `AppColors.redBorder`, teks & ikon `AppColors.red` | Untuk OTP salah/hangus, token invalid, atau kegagalan koneksi/SMTP. |
| **Tipografi** | `AppTextStyles` (`Poppins` via `google_fonts`) | Konsisten di seluruh aplikasi mobile. |

### 2.3. Rincian Komponen per Layar Mobile

1. **Pembaruan `LoginPage` ([login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart)):**
   - Menambahkan tautan **`Lupa kata sandi?`** rata kanan tepat di bawah input *Kata sandi* (`Align(alignment: Alignment.centerRight)`), dengan `TextButton` ber-padding minimal tinggi ketuk `44dp`, warna `AppColors.primary`, `fontWeight: FontWeight.w600`.
   - Saat diketuk, meneruskan email yang sedang terisi di `_emailController.text` (jika ada) sebagai `initialEmail` ke `ForgotPasswordEmailScreen` sehingga user tidak perlu mengetik ulang.
   - Mendukung argumen/hasil balik dari alur reset password: otomatis mengisi `_emailController.text` dengan email yang baru di-reset, mengosongkan `_passwordController`, dan menampilkan banner/SnackBar sukses hijau: *"Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru Anda."*

2. **Layar 1 — Input Email (`ForgotPasswordEmailScreen`):**
   - **Header:** Tombol kembali (`Kembali ke Masuk`), badge `Langkah 1 dari 3`, ikon amplop bertema di dalam kartu putih lembut `64×64`, judul `Lupa Kata Sandi?`, subjudul `Masukkan email akun Anda untuk menerima kode verifikasi (OTP) 6 digit.`
   - **Form:** Input Email dengan `prefixIcon: Icons.mail_outline_rounded`, `keyboardType: TextInputType.emailAddress`, `textInputAction: TextInputAction.done`, `autofillHints: const [AutofillHints.email]`, `inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s')), LengthLimitingTextInputFormatter(100)]`, validator `OrangTuaValidators.validateEmail`.
   - **Penanganan Cooldown & Rate Limit Cerdas:**
     - Jika server merespons `429` dengan `status == 'cooldown'` (masih dalam 60 detik sejak pengiriman terakhir), tampilkan **Banner Amber** lengkap dengan hitungan mundur detik berjalan **ditambah tombol teks `"Sudah menerima kode? Masukkan OTP"`** yang langsung membawa user ke Layar 2 dengan sisa cooldown tersinkron. Ini sangat membantu jika orang tua tidak sengaja menekan tombol Back setelah OTP terkirim.
     - Jika server merespons `429` karena batas per jam (`5x/jam per email` atau `15x/jam per IP`), tampilkan **Banner Amber Warning** berisi pesan durasi dari server (detik / menit / jam) dan hitungan mundur aktif berbasis `retry_after_seconds` hingga boleh mencoba lagi.
   - **Tombol Utama:** `Kirim Kode OTP` (menonaktifkan tap ganda saat loading atau selama countdown aktif).

3. **Layar 2 — Verifikasi 6 Digit OTP (`ForgotPasswordOtpScreen`):**
   - **Header:** Tombol kembali (`Ganti Email`), badge `Langkah 2 dari 3`, judul `Verifikasi Kode OTP`, subjudul `Masukkan 6 digit kode OTP yang dikirim ke <maskedEmail>.`
   - **Banner Info Terkirim:** Kotak hijau lembut menampilkan pesan sukses (`Kode OTP 6 digit telah terkirim ke email Anda. Silakan periksa kotak masuk atau folder spam.`).
   - **Widget 6 Kotak Input OTP (`OtpPinInputField`) — Zero Extra Dependency & Anti-Bug Keyboard Android:**
     - Menggunakan **arsitektur 1 `TextField` tersembunyi/overlay + 6 kotak visual interaktif (`Expanded` dalam `Row`)**, bukan 6 `TextField` terpisah yang rawan bug *Backspace* pada Gboard/Samsung Keyboard Android.
     - Properti input: `keyboardType: TextInputType.number`, `maxLength: 6`, `autofillHints: const [AutofillHints.oneTimeCode]`, `inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)]`.
     - Keunggulan UX untuk orang tua:
       - Ketuk kotak mana saja langsung membuka papan ketik angka.
       - Menempel (*paste*) 6 digit kode langsung dari aplikasi Gmail otomatis mengisi keenam kotak sekaligus (karakter spasi/strip otomatis disaring).
       - Tombol *Backspace* bekerja mulus mundur satu per satu di seluruh perangkat Android/iOS.
       - Kotak yang sedang aktif ditandai border `AppColors.primary` + animasi halus; saat error seluruh kotak berubah border `AppColors.red`.
     - Catatan bantuan di bawah kotak: *"Kode berlaku 10 menit. Anda bisa langsung menempel (paste) 6 digit kode dari email. Belum masuk? Cek folder Spam atau Promosi."*
   - **Tombol Utama:** `Verifikasi Kode OTP` (otomatis nonaktif jika digit < 6 atau sedang memuat).
   - **Seksi Kirim Ulang OTP dengan Timer Akurat Pasca-Background (`WidgetsBindingObserver`):**
     - Menyimpan target waktu akhir `_cooldownEndTime = DateTime.now().add(Duration(seconds: seconds))` (bukan sekadar pengurangan variabel per detik).
     - Mengimplementasikan `WidgetsBindingObserver.didChangeAppLifecycleState(AppLifecycleState.resumed)` agar ketika pengguna berpindah ke aplikasi **Gmail** untuk membaca kode lalu kembali ke **Prevanta**, sisa waktu cooldown/rate limit langsung dihitung ulang akurat terhadap jam perangkat.
     - Mendukung **2 jenis kunci waktu tunggu** pada tombol Kirim Ulang:
       1. Cooldown normal **60 detik**: label tombol `Kirim ulang kode dalam XX detik`.
       2. Rate limit per jam (`429` dengan `retry_after_seconds` > 60): label tombol & banner amber menampilkan durasi ramah pengguna dalam **menit / jam** (mis. `Coba kirim ulang dalam 58 menit` atau `1 jam 2 menit`), selaras dengan pesan server [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php#L123-L145).

4. **Layar 3 — Buat Kata Sandi Baru (`ForgotPasswordResetScreen`):**
   - **Proteksi Keluar Tidak Sengaja (`PopScope`):** Jika user menekan tombol Back sistem saat sudah berada di Langkah 3, tampilkan dialog konfirmasi ringkas (*"Batalkan atur ulang kata sandi? Anda perlu meminta kode OTP baru jika kembali."*) agar `reset_token` yang sudah terverifikasi tidak terbuang sia-sia.
   - **Header:** Badge `Langkah 3 dari 3`, judul `Buat Kata Sandi Baru`, subjudul `Verifikasi akun <maskedEmail> berhasil. Silakan masukkan kata sandi baru Anda.`
   - **Banner Info Valid:** Kotak hijau lembut menampilkan pesan `Kode OTP valid. Silakan buat kata sandi baru Anda.`
   - **Input 1 — Kata Sandi Baru (`password`):**
     - `prefixIcon: Icons.lock_outline_rounded`, toggle mata (`obscureText`), `inputFormatters: [LengthLimitingTextInputFormatter(64)]`, `autofillHints: const [AutofillHints.newPassword]`, `textInputAction: TextInputAction.next`.
     - `hintText: '8–64 karakter'`, `helperText: '8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka.'`.
     - Validator: `OrangTuaValidators.validateRegisterPassword` (**tidak di-trim**).
   - **Input 2 — Konfirmasi Kata Sandi Baru (`password_confirmation`):**
     - `prefixIcon: Icons.verified_user_outlined`, toggle mata (`obscureText`), `inputFormatters: [LengthLimitingTextInputFormatter(64)]`, `autofillHints: const [AutofillHints.newPassword]`, `textInputAction: TextInputAction.done`.
     - `hintText: 'Ulangi kata sandi baru'`.
     - Validator: `OrangTuaValidators.validateRegisterPasswordConfirmation` (**tidak di-trim**).
   - **Tombol Utama:** `Simpan Kata Sandi Baru`.
   - **Penanganan Token Kedaluwarsa (>15 menit):** Jika server mengembalikan `410` / `status == 'invalid_token'`, tampilkan dialog informatif lalu arahkan kembali ke `ForgotPasswordEmailScreen` dengan email sudah terisi.

---

## 3. Kontrak REST API (Laravel `prevanta` ↔ Flutter `prevanta_mobile`)

Seluruh endpoint bersifat **publik** (tanpa token Sanctum) karena digunakan oleh pengguna yang lupa kata sandi, dan menggunakan ulang **100%** [PasswordResetOtpService.php](file:///d:/laragon/www/prevanta/app/Services/PasswordResetOtpService.php) serta 3 `RateLimiter` di [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php).

### 3.1. Daftar Endpoint Baru di [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php)

| Method & URL | Controller Action | Middleware Throttle | Fungsi |
| :--- | :--- | :--- | :--- |
| `POST /api/forgot-password/request-otp` | `Api\PasswordResetOtpController@requestOtp` | `throttle:password-otp-request` | Langkah 1 & Kirim Ulang OTP (5x/jam per email, 15x/jam per IP, cooldown 60 detik). |
| `POST /api/forgot-password/verify-otp` | `Api\PasswordResetOtpController@verifyOtp` | `throttle:password-otp-verify` | Langkah 2: Verifikasi 6 digit OTP (10x/15 mnt, maks 5x salah di DB) → terbitkan `reset_token` 64 char. |
| `POST /api/forgot-password/reset-password` | `Api\PasswordResetOtpController@resetPassword` | `throttle:password-otp-reset` | Langkah 3: Simpan kata sandi baru (5x/15 mnt), tandai `used_at`, cabut semua token Sanctum & sesi web. |

### 3.2. Spesifikasi Payload & Kode HTTP per Endpoint

#### A. `POST /api/forgot-password/request-otp`
- **Request Body:**
  ```json
  {
    "email": "siti.aminah@gmail.com",
    "is_resend": false
  }
  ```
  *(Field `is_resend` bersifat opsional `boolean`; jika `true`, pesan sukses menjadi `"Kode OTP baru telah terkirim ke email Anda. Kode OTP lama sudah tidak berlaku."` persis seperti versi Website.)*
- **Matriks Response:**

| HTTP | `data.status` | Kondisi | Contoh `message` & Field `data` Penting |
| :--- | :--- | :--- | :--- |
| `200` | `sent` | Email terdaftar & OTP terkirim | `email`, `masked_email`, `expires_in_seconds: 600`, `cooldown_remaining_seconds: 60`. |
| `404` | `not_found` | Email tidak ada di tabel `users` | `"Email Tidak Terdaftar. Silahkan Coba Masukkan Email yang benar."` + `errors.email`. |
| `422` | — | Format email kosong / invalid / >100 | Standard Laravel validation JSON (`message` + `errors.email`). |
| `429` | `cooldown` | Meminta ulang < 60 detik | `"Mohon tunggu X detik sebelum meminta kode OTP baru."`, `email`, `masked_email`, `cooldown_remaining_seconds`, `retry_after_seconds`. |
| `429` | *(throttle)* | Melebihi 5x/jam email atau 15x/jam IP | Dari [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php#L36-L49): `"Terlalu banyak permintaan kode OTP. Silakan coba lagi dalam X menit / Y jam."`, `data.retry_after_seconds`. |
| `503` | `mail_failed` | Koneksi Gmail SMTP bermasalah | `"Gagal mengirim email OTP saat ini. Silakan periksa koneksi atau coba beberapa saat lagi."` |

#### B. `POST /api/forgot-password/verify-otp`
- **Request Body:**
  ```json
  {
    "email": "siti.aminah@gmail.com",
    "otp": "482910"
  }
  ```
- **Validasi API (`VerifyPasswordOtpApiRequest`):**
  - `email`: `['bail', 'required', 'string', 'email', 'max:100']` (dinormalisasi `strtolower(trim(...))`).
  - `otp`: `['bail', 'required', 'digits:6']` (dinormalisasi hapus non-digit).
- **Matriks Response:**

| HTTP | `data.status` | Kondisi | Field `data` & Perilaku Mobile |
| :--- | :--- | :--- | :--- |
| `200` | `verified` | OTP benar & masih aktif | `email`, `masked_email`, `reset_token` (64 char), `expires_in_seconds: 900` → navigasi ke Langkah 3. |
| `422` | `mismatch` | OTP salah (percobaan 1–4) | `remaining_attempts` (1–4) + `errors.otp` → tampilkan sisa percobaan & kosongkan kotak OTP. |
| `422` | `locked` | Salah ke-5 kalinya (OTP hangus) | `"Batas percobaan kode OTP telah habis. Silakan minta kode OTP baru."` → arahkan tap *Kirim Ulang*. |
| `422` | `expired` | OTP > 10 menit | `"Kode OTP telah kedaluwarsa. Silakan kirim ulang kode OTP baru."` → arahkan tap *Kirim Ulang*. |
| `422` | `invalid` | Tidak ada OTP aktif | `"Kode OTP tidak valid atau sudah kedaluwarsa. Silakan minta kode OTP baru."` |
| `429` | *(throttle)* | Melebihi 10x / 15 menit | Pesan tunggu dalam menit + `data.retry_after_seconds`. |

#### C. `POST /api/forgot-password/reset-password`
- **Request Body:**
  ```json
  {
    "email": "siti.aminah@gmail.com",
    "reset_token": "64_karakter_token_dari_verify_otp",
    "password": "SandiBaru123",
    "password_confirmation": "SandiBaru123"
  }
  ```
- **Validasi API (`ResetPasswordWithOtpApiRequest`):**
  - `email`: `['bail', 'required', 'string', 'email', 'max:100']`.
  - `reset_token`: `['bail', 'required', 'string', 'size:64']`.
  - `password`: `['bail', 'required', 'string', 'min:8', 'max:64', 'confirmed']` (**TIDAK di-trim**).
  - `password_confirmation`: `['bail', 'required', 'string', 'min:8', 'max:64']` (**TIDAK di-trim**).
- **Matriks Response:**

| HTTP | `data.status` | Kondisi | Field `data` & Perilaku Mobile |
| :--- | :--- | :--- | :--- |
| `200` | `reset` | Sandi berhasil diubah & token lama dicabut | `"Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru Anda."` → kembali ke `LoginPage`. |
| `410` | `invalid_token` | `reset_token` salah, sudah dipakai, atau > 15 mnt | `"Sesi atur ulang kata sandi tidak valid atau telah kedaluwarsa. Silakan ulangi permintaan OTP."` → kembali ke Langkah 1. |
| `422` | — | Sandi < 8 / > 64 / konfirmasi tidak cocok | Standard Laravel validation JSON (`errors.password`, `errors.password_confirmation`). |
| `429` | *(throttle)* | Melebihi 5x / 15 menit | Pesan tunggu dalam menit + `data.retry_after_seconds`. |

---

## 4. Matriks Validasi & Keamanan (Client Flutter vs Server Laravel)

| Aspek | Sisi Flutter (`prevanta_mobile`) | Sisi Laravel (`prevanta`) |
| :--- | :--- | :--- |
| **Email** | Formatter blokir spasi + maks `100` karakter; normalisasi `trim().toLowerCase()`; validator `OrangTuaValidators.validateEmail`. | `Str::lower(trim(...))`, `required\|string\|email\|max:100`, pencarian case-insensitive `LOWER(email)`. |
| **Kode OTP** | 6 kotak angka (`digitsOnly`, maks `6`), mendukung paste & `AutofillHints.oneTimeCode`, validator `OrangTuaValidators.validateOtp`. | `digits:6`, hash `bcrypt`, berlaku `10` menit, maks `5` kali salah sebelum hangus otomatis. |
| **Reset Token** | Disimpan **hanya di memori sementara** (argumen navigasi layar Langkah 3), **TIDAK** pernah disimpan ke `SharedPreferences` atau SQLite lokal. | Token acak 64 karakter, disimpan sebagai hash `SHA-256`, berlaku `15` menit, sekali pakai (`used_at` + `lockForUpdate()`). |
| **Kata Sandi Baru** | `LengthLimitingTextInputFormatter(64)` pada kedua field, panjang `8–64`, **tidak di-trim**, helper jujur tanpa syarat simbol palsu. | `min:8\|max:64\|confirmed`, tidak di-trim, disimpan dengan `Hash::make()`. |
| **Rate Limit & Cooldown** | Live countdown berbasis `DateTime` + `WidgetsBindingObserver` + format durasi `detik / menit / jam` + cegah klik ganda saat request berjalan. | Cooldown `60` dtk per email di DB + `5x/jam` per email + `15x/jam` per IP + `10x/15 mnt` verify + `5x/15 mnt` reset, respons `429` ber-`retry_after_seconds`. |
| **Pencabutan Sesi Lama** | `AuthService.getProfile()` membersihkan sesi lokal jika menerima `401 Unauthorized` (karena token dicabut pasca-reset di perangkat lain). | `DB::transaction`: `$user->tokens()->delete()` (Sanctum) + hapus baris di tabel `sessions` (Web). |
| **Timeout HTTP Mobile** | Timeout `20` detik untuk `requestPasswordOtp` (memberi ruang handshake Gmail SMTP sinkron), `12` detik untuk `verifyPasswordOtp` & `resetPasswordWithOtp`. | Pengiriman email sinkron dengan `try/catch` + `Log::error` & status `503` jika SMTP gagal. |
| **Dukungan Role** | Terbuka dari `LoginPage` untuk seluruh role (`orang_tua`, `kader`, `bidan`). | Mendukung seluruh akun aktif pada tabel `users`. |

---

## 5. Daftar File yang Akan Dibuat & Diubah

### 5.1. Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `app/Http/Requests/Api/VerifyPasswordOtpApiRequest.php` | **Baru** | Turunan tipis dari [VerifyPasswordOtpRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/Auth/VerifyPasswordOtpRequest.php) yang menjadikan `email` wajib (`required`) untuk request REST API stateless. |
| 2 | `app/Http/Requests/Api/ResetPasswordWithOtpApiRequest.php` | **Baru** | Turunan tipis dari [ResetPasswordWithOtpRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/Auth/ResetPasswordWithOtpRequest.php) yang menjadikan `email` dan `reset_token` wajib (`required`) untuk request REST API stateless. |
| 3 | `app/Http/Controllers/Api/PasswordResetOtpController.php` | **Baru** | Controller API dengan 3 method (`requestOtp`, `verifyOtp`, `resetPassword`) yang memanggil [PasswordResetOtpService.php](file:///d:/laragon/www/prevanta/app/Services/PasswordResetOtpService.php) dan mengembalikan JSON terstandar. |
| 4 | [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) | **Edit** | Menambahkan 3 route publik di bawah grup Authentication: `/forgot-password/request-otp`, `/forgot-password/verify-otp`, `/forgot-password/reset-password` lengkap dengan middleware `throttle:...`. |
| 5 | `tests/Feature/Api/PasswordResetOtpApiTest.php` | **Baru** | Feature Test PHPUnit komprehensif untuk seluruh alur API, validasi wajib API, cooldown 60 detik, rate limit 429 + `retry_after_seconds` & format menit/jam, salah OTP 5x, expired, token single-use, dan pencabutan token Sanctum. |

### 5.2. Mobile Flutter (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [lib/core/config/api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) | **Edit** | Menambahkan 3 getter endpoint: `forgotPasswordRequestOtp`, `forgotPasswordVerifyOtp`, dan `forgotPasswordResetPassword`. |
| 2 | [lib/core/utils/orang_tua_validators.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/utils/orang_tua_validators.dart) | **Edit** | Menambahkan `otpExactLength = 6`, `validateOtp()`, `maskEmail()`, dan `formatWaitDuration(int seconds)` (detik / menit / jam — sinkron dengan [AppServiceProvider.php](file:///d:/laragon/www/prevanta/app/Providers/AppServiceProvider.php#L123-L145)). |
| 3 | `lib/features/auth/models/password_reset_models.dart` | **Baru** | Model respons API (`PasswordOtpRequestResult`, `PasswordOtpVerifyResult`, `PasswordResetSubmitResult`) beserta argumen navigasi antar-layar (`ForgotPasswordEmailArgs`, `ForgotPasswordOtpArgs`, `ForgotPasswordResetArgs`, `LoginScreenArgs`). |
| 4 | [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Menambahkan method `requestPasswordOtp()`, `verifyPasswordOtp()`, `resetPasswordWithOtp()` dengan parsing error 404/410/422/429/503 + timeout aman, serta pembersihan sesi otomatis pada `getProfile()` bila server merespons `401`. |
| 5 | `lib/features/auth/widgets/forgot_password_widgets.dart` | **Baru** | Komponen bersama: `ForgotPasswordScaffoldLayout` (header `freshPinkGradient`, badge langkah, bottom sheet `#FFF7F8`), `ForgotPasswordStatusBanner` (sukses/amber/error), `OtpPinInputField` (6 kotak angka interaktif ramah Android/iOS dengan paste & backspace mulus), dan `ForgotPasswordPrimaryButton`. |
| 6 | `lib/features/auth/screens/forgot_password_email_screen.dart` | **Baru** | Layar Langkah 1 (Input Email, validasi, banner error email tidak terdaftar / cooldown 60 dtk + tombol loncat ke OTP / rate limit jam). |
| 7 | `lib/features/auth/screens/forgot_password_otp_screen.dart` | **Baru** | Layar Langkah 2 (6 kotak OTP, `WidgetsBindingObserver` untuk timer akurat saat balik dari Gmail, tombol Kirim Ulang OTP dengan countdown detik/menit/jam). |
| 8 | `lib/features/auth/screens/forgot_password_reset_screen.dart` | **Baru** | Layar Langkah 3 (Input Kata Sandi Baru & Konfirmasi 8–64 karakter, toggle mata, `PopScope` konfirmasi batal, penanganan token kedaluwarsa, navigasi sukses ke Login). |
| 9 | [lib/features/auth/screens/login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart) | **Edit** | Menambahkan tautan `Lupa kata sandi?` di bawah kolom kata sandi + dukungan prefill email & feedback sukses setelah reset kata sandi. |
| 10 | [lib/app/routes/app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart) & [lib/app/app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart) | **Edit** | Mendaftarkan konstanta route `forgotPassword`, `forgotPasswordVerifyOtp`, `forgotPasswordReset` serta `onGenerateRoute` type-safe untuk meneruskan argumen antar-layar. |
| 11 | `test/features/auth/forgot_password_otp_test.dart` | **Baru** | Unit test (`validateOtp`, `formatWaitDuration`, `maskEmail`, parsing JSON 200/404/410/422/429/503) + Widget test (`LoginPage` tombol `Lupa kata sandi?`, `OtpPinInputField` input/paste/backspace, ketiga layar di viewport sempit `360×640` tanpa overflow). |

---

## 6. Task Board Eksekusi (Step-by-Step)

### Fase 1: REST API Backend (`d:\laragon\www\prevanta`)
- [ ] **Step 1.1:** Buat `VerifyPasswordOtpApiRequest` dan `ResetPasswordWithOtpApiRequest` di `app/Http/Requests/Api/`.
- [ ] **Step 1.2:** Buat `app/Http/Controllers/Api/PasswordResetOtpController.php` dan daftarkan 3 endpoint publik ber-throttle di [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php).
- [ ] **Step 1.3:** Buat & jalankan Feature Test PHPUnit (`tests/Feature/Api/PasswordResetOtpApiTest.php`) serta jalankan Laravel Pint:
  ```bash
  php artisan test --compact tests/Feature/Api/PasswordResetOtpApiTest.php tests/Feature/Auth/PasswordResetOtpWebTest.php
  vendor/bin/pint --dirty --format agent
  ```

### Fase 2: Konfigurasi, Validator, Model, & Service Mobile (`d:\laragon\www\prevanta_mobile`)
- [ ] **Step 2.1:** Perbarui [api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) (3 endpoint) dan [orang_tua_validators.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/utils/orang_tua_validators.dart) (`validateOtp`, `maskEmail`, `formatWaitDuration`).
- [ ] **Step 2.2:** Buat `lib/features/auth/models/password_reset_models.dart`.
- [ ] **Step 2.3:** Tambahkan 3 method OTP + perbaikan `401` pada `getProfile()` di [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart).

### Fase 3: Komponen UI & 3 Layar Alur Lupa Kata Sandi Mobile
- [ ] **Step 3.1:** Buat `lib/features/auth/widgets/forgot_password_widgets.dart` (layout gradient + sheet, banner status 3 varian, `OtpPinInputField` 6 kotak anti-bug keyboard Android, tombol CTA).
- [ ] **Step 3.2:** Buat `forgot_password_email_screen.dart` (Langkah 1), `forgot_password_otp_screen.dart` (Langkah 2 + `WidgetsBindingObserver`), dan `forgot_password_reset_screen.dart` (Langkah 3 + `PopScope`).
- [ ] **Step 3.3:** Perbarui [login.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/login.dart) (tautan `Lupa kata sandi?` + prefill & feedback sukses), [app_routes.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/routes/app_routes.dart), dan [app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart).

### Fase 4: Pengujian Otomatis & Uji End-to-End (Mobile ↔ Backend Lokal)
- [ ] **Step 4.1:** Buat unit test & widget test pada `test/features/auth/forgot_password_otp_test.dart`.
- [ ] **Step 4.2:** Jalankan static analysis & test Flutter:
  ```bash
  flutter analyze
  flutter test test/features/auth/forgot_password_otp_test.dart test/non_functional/usability_mobile_test.dart
  ```
- [ ] **Step 4.3:** Uji manual end-to-end di Emulator Android / HP Fisik terhubung ke Laravel lokal (dengan `.env` Gmail SMTP aktif):
  1. Uji email tidak terdaftar → error eksplisit inline.
  2. Uji email terdaftar → terima email OTP di HP → buka Gmail lalu kembali ke Prevanta → *paste* 6 digit → timer cooldown tetap akurat.
  3. Uji salah OTP → sisa percobaan berkurang → salah ke-5x OTP hangus.
  4. Uji spam kirim ulang → cooldown 60 detik tampil → uji batas 5x/jam tampil warning sisa menit/jam.
  5. Uji ubah sandi baru (`8–64` karakter) → kembali ke Login → masuk sukses dengan sandi baru & sandi lama tertolak.

---

## 7. Keputusan Terkunci & Poin Konfirmasi Ringan Sebelum Eksekusi

### Keputusan Terkunci (Mewarisi 100% Versi Website)
1. **Media & Infrastruktur:** Email via **Gmail SMTP + App Password** (akun Gmail khusus sistem `Prevanta - Posyandu Jambu 77`, tidak perlu konfigurasi tambahan bila `.env` backend sudah aktif).
2. **Cakupan Role:** Semua role aktif (`orang_tua`, `kader`, `bidan`).
3. **Alur & Kebijakan Keamanan:** 3 layar terpisah (**Input Email → Verifikasi 6 Digit OTP → Buat Kata Sandi Baru**), OTP 6 digit berlaku **10 menit**, maks **5x salah**, `reset_token` berlaku **15 menit** sekali pakai, kata sandi baru **8–64 karakter**, cooldown **60 detik**, batas **5x/jam per email** & **15x/jam per IP**, serta **warning durasi tunggu dalam detik/menit/jam** saat terkena limit.
4. **Tanpa Tambahan Dependency Pubspec:** Widget 6 kotak OTP dibangun secara native dengan Flutter SDK agar ringan, bebas konflik versi paket, dan stabil di Android/iOS.

### Catatan Tambahan untuk Disetujui Sebelum Implementasi
1. **Cakupan Dua Repositori:** Implementasi membutuhkan penambahan 3 endpoint REST API + Feature Test di backend **`d:\laragon\www\prevanta`** (Fase 1) sebelum aplikasi **`d:\laragon\www\prevanta_mobile`** (Fase 2–4) dapat terhubung.
2. **Auto-Clean Sesi Tercabut (`401`):** Disarankan menyertakan perbaikan ringan di `AuthService.getProfile()` agar perangkat lain yang token Sanctum-nya dicabut saat reset password otomatis kembali ke halaman Login pada pengecekan profil berikutnya.
