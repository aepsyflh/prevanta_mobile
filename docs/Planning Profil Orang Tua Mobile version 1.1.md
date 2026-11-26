# Planning & Spesifikasi Teknis: Revisi Validasi, Batas Karakter, & Keamanan Kata Sandi Profil Orang Tua Mobile (Version 1.1)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.1` (Revisi atas [Planning Profil Orang Tua Mobile version 1.0.md](file:///d:/laragon/www/prevanta_mobile/docs/Planning%20Profil%20Orang%20Tua%20Mobile%20version%201.0.md), diselaraskan 100% dengan backend & web [Planning Profil Orang Tua version 1.1.md](file:///d:/laragon/www/prevanta/docs/Planning%20Profil%20Orang%20Tua%20version%201.1.md))  
> Dokumen ini merupakan spesifikasi teknis resmi untuk perbaikan sisi **Flutter Mobile (`prevanta_mobile`)** sebelum perubahan kode dieksekusi. Tidak ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

---

## 1. Latar Belakang, Audit Kode Mobile Saat Ini, & Ringkasan Perubahan (v1.0 → v1.1)

Backend Laravel (`prevanta`) telah diperbarui ke **version 1.1** ([UpdateProfilOrangTuaRequest.php](file:///d:/laragon/www/prevanta/app/Http/Requests/OrangTua/UpdateProfilOrangTuaRequest.php) & [Api/AuthController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AuthController.php)). Hasil audit menyeluruh terhadap kode `prevanta_mobile` dan tangkapan layar aplikasi saat ini menemukan **6 kesenjangan kritis** antara aplikasi mobile dengan backend v1.1:

1. **Fitur Ubah Kata Sandi di Mobile Saat Ini Putus (*Breaking 422*) terhadap Backend v1.1:**
   - Backend `POST /api/ortu/profil` kini **mewajibkan `current_password`** (terverifikasi via `Hash::check()`) setiap kali user ingin mengganti kata sandi.
   - Pada kode mobile saat ini ([profil_orang_tua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/profil_orang_tua.dart#L29-L36), [profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1241-L1349), dan [profil_orang_tua_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/profil_orang_tua_service.dart#L85-L126)), kolom maupun field payload `current_password` **belum ada**, sehingga permintaan ganti kata sandi dari Flutter pasti ditolak server (`422 Unprocessable Entity`).
2. **Nama Lengkap Orang Tua Masih Menerima Angka, Simbol, & Terlalu Panjang (hingga 100 Karakter):**
   - Di [profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1053), regex nama masih `^[a-zA-Z\s\.,'\-]+$` dengan batas `LengthLimitingTextInputFormatter(100)`, tanpa batas minimal `2` karakter, dan tanpa filter input huruf & spasi.
   - Terbukti pada tampilan aplikasi saat ini, user masih dapat mengetikkan deretan angka (`133333...24242`) ke kolom **Nama Lengkap Orang Tua**.
3. **Kata Sandi Baru & Konfirmasi Belum Dibatasi Panjang Maksimal (`64` Karakter) & Helper Text Tidak Sesuai:**
   - Di [profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1277-L1344), kedua input kata sandi belum memiliki `LengthLimitingTextInputFormatter(64)` — terbukti user masih dapat mengetikkan puluhan hingga ratusan karakter yang melebihi batas aman `bcrypt` (72 byte).
   - Helper text *Kata Sandi Baru* masih berbunyi *"Gunakan kombinasi huruf, angka, dan simbol."*, padahal aturan v1.1 cukup panjang **`8–64` karakter**.
   - Validasi silang (*cross-field validation*) untuk kondisi pengisian parsial (misal hanya mengisi `current_password` atau hanya mengisi `password_confirmation`) serta larangan sandi baru sama dengan sandi saat ini (`different:current_password`) belum diterapkan di client.
4. **Validasi Format Email di Client Masih Longgar / Tidak Konsisten:**
   - Di [profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1054), regex email `^[^@\s]+@[^@\s]+\.[^@\s]+$` masih terlalu longgar terhadap karakter simbol ilegal di domain dan belum memblokir spasi saat mengetik.
   - Di [register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart#L460), regex email `^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$` justru terlalu sempit (menolak TLD > 4 huruf seperti `.online`/`.digital`) dan belum memiliki batas panjang `max:100`.
5. **Validasi Halaman Registrasi Mobile (`RegisterPage`) Belum Selaras dengan API v1.1:**
   - Di [register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart#L388-L657), belum ada `inputFormatters` maupun validasi v1.1 untuk `nama` (`2–60` huruf & spasi), `nik` (tepat `16` digit angka), `email` (maks `100` karakter), `no_hp` (`8–13` digit angka — sekaligus menutup temuan test `USA-02b` di [usability_mobile_test.dart](file:///d:/laragon/www/prevanta_mobile/test/non_functional/usability_mobile_test.dart#L93-L121)), serta `password` & `password_confirmation` (`8–64` karakter).
   - Selain itu, dua `DropdownButtonFormField` pada `RegisterPage` (baris 498 & 538) belum mengaktifkan `isExpanded: true` (temuan `USA-01a`).
6. **Detail UX & Proteksi Overflow Teks Panjang (60 Karakter):**
   - `ProfilInputField` menggunakan `errorMaxLines: 2` ([profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L679)) yang berisiko memotong pesan error validasi panjang di layar sempit (`360dp`); dinaikkan ke `errorMaxLines: 3`.
   - Dialog logout (`showPrevantaLogoutDialog` di [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L159-L169)) membatasi nama hanya `maxLines: 1`; disesuaikan menjadi `maxLines: 2` agar nama hingga 60 karakter tetap terbaca rapi tanpa *overflow*.

---

## 2. Keputusan Terkunci (Sinkron Penuh dengan Backend & Web Version 1.1)

Seluruh aturan berikut diselaraskan 1:1 dengan [Planning Profil Orang Tua version 1.1.md](file:///d:/laragon/www/prevanta/docs/Planning%20Profil%20Orang%20Tua%20version%201.1.md):

| No | Area | Aturan Terkunci (v1.1) | Implementasi di Flutter (`prevanta_mobile`) |
| :--- | :--- | :--- | :--- |
| 1 | **Format Nama Lengkap Orang Tua** | **Hanya huruf (`A–Z`, `a–z`) dan spasi saja** — tanpa angka, tanpa simbol/tanda baca, dan tanpa gelar akademik. Spasi awal/akhir dan spasi ganda dinormalisasi otomatis. | `NamaLengkapInputFormatter` (menyaring selain `[a-zA-Z ]`, cegah spasi awal, rapatkan spasi ganda, aman untuk IME Android) + normalisasi saat validasi & submit. |
| 2 | **Panjang Nama Lengkap** | **Minimal `2` karakter, maksimal `60` karakter.** | `LengthLimiting` maks `60` + validator `min: 2`, `max: 60`, regex `^[a-zA-Z]+(?: [a-zA-Z]+)*$`. |
| 3 | **NIK** | **Tepat `16` digit angka.** | `FilteringTextInputFormatter.digitsOnly`, `LengthLimitingTextInputFormatter(16)`, validator `length == 16`, live badge `X/16 Digit`. |
| 4 | **Email** | **Format email valid, maksimal `100` karakter**, dinormalisasi `trim().toLowerCase()`. | `FilteringTextInputFormatter.deny(RegExp(r'\s'))`, `LengthLimitingTextInputFormatter(100)`, regex email standar (`^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$`). |
| 5 | **No. HP / WhatsApp** | **`8–13` digit angka.** | `FilteringTextInputFormatter.digitsOnly`, `LengthLimitingTextInputFormatter(13)`, validator `8 <= length <= 13`. |
| 6 | **Kata Sandi Saat Ini (`current_password`)** | Opsional jika tidak mengubah kata sandi; **wajib diisi (maks `72` karakter) & terverifikasi di server** jika salah satu kolom kata sandi terisi. | Input baru di urutan teratas Card *Ubah Kata Sandi* + toggle mata + `LengthLimitingTextInputFormatter(72)` + error inline dari client & respon `422` server. |
| 7 | **Kata Sandi Baru & Konfirmasi** | **`8–64` karakter**, saling terikat, dan sandi baru **harus berbeda** dari sandi saat ini. Helper text jujur tanpa syarat simbol palsu. | `LengthLimitingTextInputFormatter(64)` pada kedua field; helper text *"8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka."* Tidak di-`trim()`. |
| 8 | **Sinkronisasi Registrasi Mobile** | Aturan `nama` (`2–60` huruf & spasi), `nik` (16 digit), `email` (`max:100`), `no_hp` (`8–13` digit), dan `password`/`password_confirmation` (`8–64`) diterapkan seragam di `RegisterPage` & `AuthService.register()`. | Berbagi satu sumber validator & formatter di `lib/core/utils/orang_tua_validators.dart` agar Profil dan Registrasi tidak pernah belang-belang lagi. |

---

## 3. Perubahan Desain UI & Alur Interaksi Mobile

```mermaid
flowchart TD
    subgraph CardSandi["Card 2: Ubah Kata Sandi (Mobile v1.1)"]
        AmberNote["ProfilAmberInfoBox:\n'Biarkan seluruh kolom kata sandi kosong jika Anda tidak ingin mengubah kata sandi saat ini.'"]
        CurrPass["1. Kata Sandi Saat Ini (current_password)\nIcon: Icons.key_outlined | max 72 | Toggle Mata"]
        NewPass["2. Kata Sandi Baru (password)\nIcon: Icons.lock_outline_rounded | 8-64 | Toggle Mata"]
        ConfPass["3. Konfirmasi Kata Sandi Baru (password_confirmation)\nIcon: Icons.verified_user_outlined | 8-64 | Toggle Mata"]
    end

    SaveBtn["Tap 'Simpan Perubahan'"] --> Normalize["Normalisasi spasi ganda 'nama' & trim 'email/nik/no_hp'\n(Password TIDAK di-trim)"]
    Normalize --> ClientVal{"_formKey.currentState.validate()?\n- Nama: huruf & spasi, 2-60 karakter\n- NIK 16 digit, Email <= 100 valid, HP 8-13 digit\n- Jika salah satu kolom sandi terisi:\n  current_password wajib,\n  password 8-64 & beda dari saat ini,\n  konfirmasi cocok"}
    ClientVal -- "Gagal" --> InlineErr["Tampilkan Error Merah Inline\n+ SnackBar Peringatan\n(Dialog Konfirmasi TIDAK dibuka)"]
    ClientVal -- "Lolos" --> Modal["Buka ProfilConfirmSaveDialog\n'Simpan Perubahan Profil?'"]
    Modal -- "Ya, Simpan" --> ApiPost["POST /api/ortu/profil (Multipart)\nsertakan current_password bila ganti sandi"]
    ApiPost -- "422 (mis. sandi saat ini salah / email/NIK duplikat)" --> ServerErr["Mapping fieldErrors ke errorText inline\n+ SnackBar pesan error"]
    ApiPost -- "200 OK" --> Success["Update AuthService.currentUserNotifier\nReset form & 3 field password + SnackBar sukses"]
```

### 3.1. Perubahan pada `ProfilIdentitasSection` ([profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1052-L1238))

- **Nama Lengkap Orang Tua (`namaController`):**
  - `inputFormatters`: `[NamaLengkapInputFormatter(maxLength: 60)]`.
  - `helperText`: diperbarui menjadi `'Sesuai KTP, hanya huruf dan spasi (2–60 karakter, tanpa gelar, angka, atau simbol).'`.
  - `autofillHints`: `const [AutofillHints.name]`.
  - `validator`: `OrangTuaValidators.validateNama`.
- **NIK (`nikController`):**
  - Tetap `FilteringTextInputFormatter.digitsOnly`, `LengthLimitingTextInputFormatter(16)`, live badge `X/16 Digit`, `validator`: `OrangTuaValidators.validateNik`.
- **Email (`emailController`):**
  - `inputFormatters`: `[FilteringTextInputFormatter.deny(RegExp(r'\s')), LengthLimitingTextInputFormatter(100)]`.
  - `autofillHints`: `const [AutofillHints.email]`.
  - `validator`: `OrangTuaValidators.validateEmail`.
- **No. HP / WhatsApp (`noHpController`):**
  - Tetap `FilteringTextInputFormatter.digitsOnly`, `LengthLimitingTextInputFormatter(13)`, `validator`: `OrangTuaValidators.validateNoHp`.

### 3.2. Perubahan pada `ProfilPasswordSection` ([profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L1241-L1349))

- **`ProfilAmberInfoBox`:**
  - Teks diperbarui menjadi: `'Biarkan seluruh kolom kata sandi kosong jika Anda tidak ingin mengubah kata sandi saat ini.'`
- **Field 1 (Baru) — `Kata Sandi Saat Ini` (`currentPasswordController`):**
  - Ditempatkan paling atas tepat di bawah `ProfilAmberInfoBox`.
  - `label`: `'Kata Sandi Saat Ini'` (`isRequired: false`).
  - `prefixIcon`: `Icons.key_outlined`.
  - `hintText`: `'Masukkan kata sandi saat ini'`.
  - `helperText`: `'Wajib diisi hanya jika Anda ingin mengganti kata sandi.'`.
  - `errorText`: `serverErrors['current_password']`.
  - `obscureText`: `obscureCurrentPassword` + `suffixIcon` tombol mata (`onToggleCurrentPassword`).
  - `inputFormatters`: `[LengthLimitingTextInputFormatter(72)]`.
  - `textInputAction`: `TextInputAction.next`.
  - `autofillHints`: `const [AutofillHints.password]`.
  - `onChanged`: `(_) => onFieldChanged('current_password')`.
  - `validator`: `OrangTuaValidators.validateCurrentPassword(...)`.
- **Field 2 — `Kata Sandi Baru` (`passwordController`):**
  - `hintText`: `'8–64 karakter'`.
  - `helperText`: `'8–64 karakter. Disarankan menggunakan kombinasi huruf dan angka.'`.
  - `inputFormatters`: `[LengthLimitingTextInputFormatter(64)]`.
  - `autofillHints`: `const [AutofillHints.newPassword]`.
  - `validator`: `OrangTuaValidators.validateNewPassword(...)`.
- **Field 3 — `Konfirmasi Kata Sandi Baru` (`passwordConfirmController`):**
  - `hintText`: `'Ulangi kata sandi baru'`.
  - `helperText`: `'Pastikan sama dengan kata sandi baru.'`.
  - `inputFormatters`: `[LengthLimitingTextInputFormatter(64)]`.
  - `textInputAction`: `TextInputAction.done`.
  - `autofillHints`: `const [AutofillHints.newPassword]`.
  - `validator`: `OrangTuaValidators.validatePasswordConfirmation(...)`.
- **Perilaku State di `ProfilOrangTuaScreen` ([profil_orang_tua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/profil_orang_tua.dart)):**
  - Menambahkan `_currentPasswordController` dan `_obscureCurrentPassword = true`.
  - Membersihkan `_currentPasswordController` pada `dispose()`, `_populateFormFromUser()`, `_resetForm()`, dan setelah penyimpanan sukses.
  - Tombol **Batal** ikut mereset `_obscureCurrentPassword = true` bersama dua toggle sandi lainnya.
  - Pada `_onSavePressed()`: menormalisasi `_namaController.text` (rapatkan spasi ganda & trim) dan `_emailController.text` (`trim().toLowerCase()`) sebelum `_formKey.currentState?.validate()`, sehingga nilai yang divalidasi di layar identik dengan nilai yang dikirim ke server.

### 3.3. Perbaikan UI Pendukung & Proteksi Overflow

1. **`ProfilInputField` ([profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L578-L738)):**
   - Tambahkan parameter opsional `Iterable<String>? autofillHints`.
   - Ubah `errorMaxLines: 2` menjadi `errorMaxLines: 3` agar pesan error Bahasa Indonesia tampil penuh tanpa terpotong di layar 360dp.
2. **`ProfilHeroCard` ([profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart#L190-L202)):**
   - Sudah aman dengan `Flexible` + `maxLines: 2, overflow: TextOverflow.ellipsis` di dalam `Expanded` (akan diverifikasi melalui widget test dengan nama 60 karakter).
3. **Dialog Logout (`showPrevantaLogoutDialog` di [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart#L159-L169)):**
   - Ubah `maxLines: 1` menjadi `maxLines: 2` (tetap `overflow: TextOverflow.ellipsis`) agar nama hingga 60 karakter tampil proporsional.
4. **Halaman Registrasi (`RegisterPage` di [register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart#L498-L572)):**
   - Tambahkan `isExpanded: true` pada kedua `DropdownButtonFormField` (`Hubungan dengan balita` & `Jenis kelamin`) untuk mencegah `RenderFlex overflow` pada layar 360px (menutup temuan `USA-01a`).

---

## 4. Spesifikasi Shared Validator, Input Formatter, & Kontrak API

### 4.1. Modul Baru: `lib/core/utils/orang_tua_validators.dart`

Untuk mencegah inkonsistensi validasi antara halaman **Profil Orang Tua** dan **Registrasi**, seluruh konstanta batas panjang, regex, formatter, dan validator dipusatkan dalam satu file utilitas murni (mudah diuji dengan unit test Dart):

- **Konstanta:**
  - `namaMinLength = 2`, `namaMaxLength = 60`
  - `nikExactLength = 16`
  - `emailMaxLength = 100`
  - `noHpMinLength = 8`, `noHpMaxLength = 13`
  - `currentPasswordMaxLength = 72`
  - `passwordMinLength = 8`, `passwordMaxLength = 64`
- **Regex:**
  - `namaRegex = RegExp(r'^[a-zA-Z]+(?: [a-zA-Z]+)*$')`
  - `emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')`
  - `digitsOnlyRegex = RegExp(r'^\d+$')`
- **Normalizer:**
  - `normalizeNama(String value)` → `value.trim().replaceAll(RegExp(r'\s+'), ' ')`
  - `normalizeEmail(String value)` → `value.trim().toLowerCase()`
- **Custom Formatter (`NamaLengkapInputFormatter extends TextInputFormatter`):**
  - Menghapus semua karakter selain huruf ASCII & spasi (`replaceAll(RegExp(r'[^a-zA-Z ]'), '')`).
  - Menghapus spasi di awal teks (`replaceFirst(RegExp(r'^ +'), '')`) dan merapatkan spasi berurutan (`replaceAll(RegExp(r' {2,}'), ' ')`).
  - Memotong panjang maksimal `60` karakter.
  - **Catatan Teknis IME Android (Gboard/SwiftKey):** Posisi kursor dihitung ulang berdasarkan jumlah karakter valid sebelum kursor (`newValue.selection.baseOffset`) lalu di-clamp ke `0..formatted.length`, dan hanya menulis ulang `composing` jika `newValue.composing.isValid` tetap berada dalam batas panjang teks yang diformat agar *keyboard composing* tidak crash atau meloncat.

### 4.2. Matriks Validasi Client-Side (Flutter) vs Server-Side (Laravel v1.1)

| Field | Input Formatter (Flutter) | Validator Client-Side (Flutter) | Validator Server-Side (`UpdateProfilOrangTuaRequest`) |
| :--- | :--- | :--- | :--- |
| `nama` | `NamaLengkapInputFormatter(maxLength: 60)` | Wajib; normalisasi spasi; `2–60` karakter; `^[a-zA-Z]+(?: [a-zA-Z]+)*$` | `bail\|required\|string\|min:2\|max:60\|regex:/^[a-zA-Z]+(?:\s[a-zA-Z]+)*$/` |
| `nik` | `digitsOnly` + `LengthLimiting(16)` | Wajib; tepat `16` digit angka | `bail\|required\|digits:16\|unique:orang_tua,nik,<ignore>` |
| `email` | `deny(RegExp(r'\s'))` + `LengthLimiting(100)` | Wajib; maks `100` karakter; format email valid | `bail\|required\|string\|email\|max:100\|unique:users,email,<ignore>` |
| `no_hp` | `digitsOnly` + `LengthLimiting(13)` | Wajib; `8–13` digit angka | `bail\|required\|digits_between:8,13` |
| `foto_profil` | `ImagePicker` Galeri | Ekstensi `jpg/jpeg/png/webp`, ukuran `<= 2 MB` | `bail\|nullable\|File::image()->types(['jpg','jpeg','png','webp'])->max('2mb')` |
| `hapus_foto` | Flag lokal `_hapusFoto` (Opsi A) | Dikirim `'1'` hanya jika ditandai hapus & tidak ada foto baru | `nullable\|boolean` |
| `current_password` | `LengthLimiting(72)` | Opsional jika 3 kolom sandi kosong; jika salah satu terisi → wajib & maks `72` karakter | `bail\|required_with:password,password_confirmation\|nullable\|string\|max:72\|Closure Hash::check()` |
| `password` | `LengthLimiting(64)` | Opsional jika 3 kolom sandi kosong; jika salah satu terisi → wajib, `8–64` karakter, dan `!= current_password` | `bail\|required_with:current_password,password_confirmation\|nullable\|string\|min:8\|max:64\|different:current_password\|confirmed` |
| `password_confirmation` | `LengthLimiting(64)` | Opsional jika 3 kolom sandi kosong; jika salah satu terisi → wajib, maks `64` karakter, dan `== password` | `bail\|required_with:current_password,password\|nullable\|string\|max:64` |

### 4.3. Matriks 9 Skenario Ubah Kata Sandi di Mobile

| `current_password` | `password` | `password_confirmation` | Lapisan Penanganan & Hasil |
| :--- | :--- | :--- | :--- |
| Kosong | Kosong | Kosong | **Lolos client & server** — profil diperbarui, sandi lama tetap. |
| Kosong | Terisi (`SandiBaru123`) | Terisi (`SandiBaru123`) | **Dicegat di client** — error inline di `Kata Sandi Saat Ini`: *"Kata sandi saat ini wajib diisi jika ingin mengubah kata sandi."* (Modal tidak dibuka). |
| Benar (belum tahu di client) | Kosong | Kosong | **Dicegat di client** — error inline di `Kata Sandi Baru` & `Konfirmasi`: wajib diisi jika ingin mengubah kata sandi. |
| Kosong | Kosong | Terisi (`SandiBaru123`) | **Dicegat di client** — error inline di `Kata Sandi Saat Ini` & `Kata Sandi Baru` (menutup celah v1.0). |
| Terisi (`SandiLama123`) | Sama (`SandiLama123`) | Sama (`SandiLama123`) | **Dicegat di client** — error inline di `Kata Sandi Baru`: *"Kata sandi baru harus berbeda dengan kata sandi saat ini."* |
| Terisi | `< 8` karakter | Sama | **Dicegat di client** — error inline: *"Kata sandi baru minimal 8 karakter."* |
| Terisi | `> 64` karakter | Sama | **Dicegah formatter** (maks 64) + **validator** *"Kata sandi baru maksimal 64 karakter."* |
| Terisi | Valid (`8–64`) | Tidak cocok | **Dicegat di client** — error inline di `Konfirmasi`: *"Konfirmasi kata sandi baru tidak cocok."* |
| **Salah** (tapi tidak kosong) | Valid (`8–64`, beda) | Cocok | **Lolos client → Ditolak server (`422`)** — `serverErrors['current_password']` tampil inline di bawah `Kata Sandi Saat Ini`: *"Kata sandi saat ini tidak sesuai."* |
| **Benar** | Valid (`8–64`, beda) | Cocok | **Lolos client & server (`200 OK`)** — sandi terbarui, 3 field sandi dikosongkan, `SnackBar` sukses tampil. |

### 4.4. Pembaruan Service HTTP Mobile

1. **`ProfilOrangTuaService.updateProfil()` ([profil_orang_tua_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/profil_orang_tua_service.dart#L85-L127)):**
   - Tambahkan parameter opsional `String? currentPassword`.
   - Normalisasi field teks sebelum dikirim:
     - `request.fields['nama'] = OrangTuaValidators.normalizeNama(nama);`
     - `request.fields['nik'] = nik.trim();`
     - `request.fields['email'] = OrangTuaValidators.normalizeEmail(email);`
     - `request.fields['no_hp'] = noHp.trim();`
   - Pengiriman field kata sandi (**tanpa `.trim()`**):
     ```dart
     final rawCurrentPassword = currentPassword ?? '';
     final rawPassword = password ?? '';
     final rawPasswordConfirmation = passwordConfirmation ?? '';
     if (rawCurrentPassword.isNotEmpty ||
         rawPassword.isNotEmpty ||
         rawPasswordConfirmation.isNotEmpty) {
       request.fields['current_password'] = rawCurrentPassword;
       request.fields['password'] = rawPassword;
       request.fields['password_confirmation'] = rawPasswordConfirmation;
     }
     ```
2. **`AuthService.register()` ([auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart#L130-L156)):**
   - Normalisasi `'name': OrangTuaValidators.normalizeNama(nama)` dan `'email': OrangTuaValidators.normalizeEmail(email)`.
   - Password & konfirmasi tetap dikirim apa adanya tanpa `.trim()`.

### 4.5. Sinkronisasi Halaman Registrasi Mobile ([register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart))

Penyesuaian 6 field input + 2 dropdown agar 100% sinkron dengan `Api/AuthController@register` (v1.1):
- **Nama lengkap orang tua:** `inputFormatters: [NamaLengkapInputFormatter(maxLength: 60)]`, `validator: OrangTuaValidators.validateNama` (min 2, max 60, huruf & spasi saja).
- **NIK:** `inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]`, `validator: OrangTuaValidators.validateNik`.
- **Email:** `inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s')), LengthLimitingTextInputFormatter(100)]`, `validator: OrangTuaValidators.validateEmail`.
- **No. HP:** `inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)]`, `validator: OrangTuaValidators.validateNoHp` (`8–13` digit angka, sekaligus meluluskan test `USA-02b`).
- **Hubungan dengan balita & Jenis kelamin:** tambahkan `isExpanded: true` pada kedua `DropdownButtonFormField` (sekaligus meluluskan test `USA-01a`).
- **Kata sandi:** `hintText: '8–64 karakter'`, `inputFormatters: [LengthLimitingTextInputFormatter(64)]`, `validator: OrangTuaValidators.validateRegisterPassword`.
- **Konfirmasi Kata sandi:** `inputFormatters: [LengthLimitingTextInputFormatter(64)]`, `validator: (v) => OrangTuaValidators.validateRegisterPasswordConfirmation(v, password: _passwordController.text)`.
- Normalisasi `_namaController.text` & `_emailController.text` sebelum validasi & pemanggilan `AuthService().register(...)`.

---

## 5. Catatan Backend Laravel & Data Lokal

> [!NOTE]
> **Tidak Ada Perubahan Kode Backend pada Tahap Ini:**  
> Seluruh perubahan backend API (`UpdateProfilOrangTuaRequest`, `Api/AuthController`, `OrangTuaBalitaSeeder`, serta 27 PHPUnit test) sudah selesai diimplementasikan pada [Planning Profil Orang Tua version 1.1.md](file:///d:/laragon/www/prevanta/docs/Planning%20Profil%20Orang%20Tua%20version%201.1.md).

- **Catatan Pengujian Lokal (Database MySQL):** Pastikan akun uji yang dipakai login di mobile sudah menggunakan nama valid (hanya huruf & spasi, 2–60 karakter — misalnya `Siti Aminah` hasil `php artisan db:seed --class=OrangTuaBalitaSeeder`), karena akun lama dengan angka atau gelar (seperti `Siti Aminah, S.Pd.` atau `13333...`) akan otomatis ditolak oleh validasi v1.1 saat disimpan.

---

## 6. Daftar File yang Akan Dibuat & Diubah (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `lib/core/utils/orang_tua_validators.dart` | **Baru** | Shared `NamaLengkapInputFormatter`, helper normalisasi `nama`/`email`, dan seluruh validator v1.1 (`nama`, `nik`, `email`, `no_hp`, `current_password`, `password`, `password_confirmation`) untuk Profil & Registrasi. |
| 2 | [lib/features/orang_tua/service/profil_orang_tua_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/profil_orang_tua_service.dart) | **Edit** | Menambahkan parameter opsional `currentPassword` pada `updateProfil()`, normalisasi `nama`/`email`, serta mengirim ketiga field kata sandi saat salah satunya terisi. |
| 3 | [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Menormalisasi `name` (spasi ganda) dan `email` (lowercase) pada method `register()`. |
| 4 | [lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart) | **Edit** | Memperbarui `ProfilInputField` (`errorMaxLines: 3`, `autofillHints`), `ProfilAmberInfoBox`, `ProfilIdentitasSection` (formatter & validator v1.1 + helper text nama), serta menambahkan field `Kata Sandi Saat Ini` + batas `64` karakter + helper text baru + validasi silang pada `ProfilPasswordSection`. |
| 5 | [lib/features/orang_tua/screens/profil_orang_tua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/profil_orang_tua.dart) | **Edit** | Menambahkan `_currentPasswordController` dan `_obscureCurrentPassword`, menyambungkan ke `ProfilPasswordSection` & `ProfilOrangTuaService.updateProfil()`, mereset pada `Batal`/simpan sukses, serta normalisasi `nama`/`email` sebelum validasi form. |
| 6 | [lib/features/orang_tua/widgets/anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart) | **Edit** | Menyesuaikan `maxLines: 2` pada teks nama user di `showPrevantaLogoutDialog` agar nama hingga 60 karakter tampil rapi. |
| 7 | [lib/features/auth/screens/register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart) | **Edit** | Menyelaraskan seluruh `inputFormatters` dan `validator` 6 field teks dengan `OrangTuaValidators` (v1.1), memperbarui hint sandi (`8–64 karakter`), dan menambahkan `isExpanded: true` pada 2 dropdown. |
| 8 | `test/features/orang_tua/profil_orang_tua_v1_1_test.dart` | **Baru** | Unit test `OrangTuaValidators` & `NamaLengkapInputFormatter` (huruf/spasi, 2–60, spasi ganda, email, matriks 9 skenario password) + Widget test `ProfilIdentitasSection`, `ProfilPasswordSection`, `ProfilHeroCard` (nama 60 karakter tanpa overflow), dan `RegisterPage`. |

---

## 7. Task Board Eksekusi (Step-by-Step)

### Fase 1: Shared Validator, Input Formatter, & Service API
- [x] **Step 1.1:** Buat `lib/core/utils/orang_tua_validators.dart` berisi `NamaLengkapInputFormatter`, normalizer, dan seluruh validator v1.1.
- [x] **Step 1.2:** Perbarui [profil_orang_tua_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/profil_orang_tua_service.dart) (`currentPassword` + normalisasi `nama`/`email`) dan [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) (normalisasi `name`/`email` pada `register()`).

### Fase 2: UI & State Halaman Profil Orang Tua
- [x] **Step 2.1:** Perbarui [profil_orang_tua_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/profil_orang_tua_widgets.dart) (`ProfilInputField`, `ProfilAmberInfoBox`, `ProfilIdentitasSection`, dan `ProfilPasswordSection` dengan input *Kata Sandi Saat Ini* + batas `64` karakter + helper text v1.1).
- [x] **Step 2.2:** Perbarui [profil_orang_tua.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/profil_orang_tua.dart) (`_currentPasswordController`, `_obscureCurrentPassword`, reset tombol *Batal*, normalisasi sebelum validasi, dan integrasi payload ke `updateProfil()`).
- [x] **Step 2.3:** Perbarui `maxLines: 2` pada `showPrevantaLogoutDialog` di [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart).

### Fase 3: Sinkronisasi Halaman Registrasi Mobile
- [x] **Step 3.1:** Perbarui [register.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/screens/register.dart) agar memakai `OrangTuaValidators` & `NamaLengkapInputFormatter` pada 6 field teks serta `isExpanded: true` pada kedua dropdown.

### Fase 4: Pengujian Otomatis & Verifikasi Akhir
- [x] **Step 4.1:** Buat unit test & widget test pada `test/features/orang_tua/profil_orang_tua_v1_1_test.dart`.
- [x] **Step 4.2:** Jalankan static analysis & test Flutter:
  ```bash
  flutter analyze
  flutter test test/features/orang_tua/profil_orang_tua_v1_1_test.dart test/non_functional/usability_mobile_test.dart
  ```
- [ ] **Step 4.3:** Uji manual end-to-end ke backend Laravel lokal (ubah profil tanpa ganti sandi, uji `current_password` salah → 422 inline, uji ganti sandi sukses → login ulang dengan sandi baru, uji input angka/simbol pada nama otomatis tersaring, serta uji registrasi akun baru).
