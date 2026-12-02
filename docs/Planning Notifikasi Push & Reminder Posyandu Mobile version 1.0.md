# Planning & Spesifikasi Teknis: Fitur Real-Time Push Notification, Reminder Acara Posyandu, & Suara Kustom (Version 1.0)

> [!IMPORTANT]
> **Versi Dokumen:** `version 1.0`  
> Dokumen ini merupakan spesifikasi teknis resmi untuk meningkatkan sistem notifikasi pada aplikasi **`prevanta_mobile` (Flutter)** dan backend **`prevanta` (Laravel 13)** — dari sekadar daftar jadwal di dalam aplikasi (*in-app list*) menjadi **sistem Pop-Up Notifikasi Real-Time (*Heads-Up Banner* seperti WhatsApp) + Pengingat Otomatis Acara Posyandu + Suara Notifikasi Kustom**.  
> Tidak ada file kode aplikasi yang diubah pada tahap penyusunan planning ini.

---

## 1. Audit Kondisi Saat Ini & Analisis Kesenjangan (*Gap Analysis*)

Saat ini aplikasi Prevanta telah memiliki **tampilan notifikasi di dalam aplikasi (*in-app*)** berupa ikon lonceng dengan *badge* angka di Dashboard Orang Tua serta halaman daftar jadwal Posyandu. Namun, sistem tersebut belum mampu menjangkau orang tua secara proaktif saat aplikasi tidak sedang dibuka.

### 1.1. Audit Aplikasi Mobile Flutter (`d:\laragon\www\prevanta_mobile`)

| Komponen Mobile | Status Saat Ini | Temuan & Kesenjangan Teknis |
| :--- | :--- | :--- |
| [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) & [notifikasi_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/notifikasi_service.dart) | **In-App List Saja** | Hanya mengambil daftar jadwal via `GET /api/ortu/jadwal` saat layar dibuka manual. Tidak ada pop-up sistem, tidak ada penjadwalan pengingat, belum ada tombol pengaturan pengingat/suara, dan belum mendukung *deep-link highlight* ke `jadwal_id` tertentu. |
| [anakku.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart) & [anakku_widgets.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/widgets/anakku_widgets.dart) | **Badge Statis** | `PrevantaAppBar` menampilkan angka `notifCount` dari API, tetapi belum memicu sinkronisasi pengingat lokal ataupun dialog izin notifikasi Android 13+/iOS. |
| [pubspec.yaml](file:///d:/laragon/www/prevanta_mobile/pubspec.yaml) | **Belum Ada Plugin Notifikasi** | Belum memasang `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, dan `flutter_timezone` (SDK aktif: Flutter `3.47.1` / Dart `^3.13.1`). |
| [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts) & [android/settings.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/settings.gradle.kts) | **Belum Siap Notifikasi & FCM** | Belum mengaktifkan `isCoreLibraryDesugaringEnabled = true` (wajib untuk `flutter_local_notifications`), belum ada plugin `com.google.gms.google-services`, belum ada `google-services.json`, dan `applicationId` masih `com.example.prevanta_mobile` (AGP `9.1.0`, Gradle `9.3.1`). |
| [AndroidManifest.xml](file:///d:/laragon/www/prevanta_mobile/android/app/src/main/AndroidManifest.xml) | **Belum Ada Izin & Receiver** | Belum memiliki izin `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, metadata default channel FCM, maupun receiver *boot reschedule* untuk pengingat lokal. |
| `android/app/src/main/res/raw/` & `drawable/` | **Belum Ada Aset** | Belum terdapat file suara kustom (`.wav`/`.mp3`), `keep.xml` (proteksi R8 *resource shrinking* saat build release), maupun ikon notifikasi monokrom (`ic_stat_prevanta`) untuk status bar Android. |
| [ios/Runner/Info.plist](file:///d:/laragon/www/prevanta_mobile/ios/Runner/Info.plist) & [AppDelegate.swift](file:///d:/laragon/www/prevanta_mobile/ios/Runner/AppDelegate.swift) | **Default Template** | Belum mendaftarkan `UNUserNotificationCenter` delegate, `UIBackgroundModes` (`remote-notification`), `GoogleService-Info.plist`, maupun bundel audio `.wav`/`.caf`. |
| [main.dart](file:///d:/laragon/www/prevanta_mobile/lib/main.dart), [app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart), & [auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Belum Terintegrasi** | `main.dart` belum menginisialisasi Firebase & Notification Service; `MaterialApp` belum memiliki global `navigatorKey` untuk navigasi saat pop-up diketuk; `login()` & `logout()` belum mendaftarkan/mencabut token FCM perangkat. |

### 1.2. Audit Backend Laravel (`d:\laragon\www\prevanta`)

| Komponen Backend | Status Saat Ini | Temuan & Kesenjangan Teknis |
| :--- | :--- | :--- |
| [create_jadwal_table.php](file:///d:/laragon/www/prevanta/database/migrations/2026_09_22_171035_create_jadwal_table.php) & [Jadwal.php](file:///d:/laragon/www/prevanta/app/Models/Jadwal.php) | **Tanpa Kolom Jam** | Tabel `jadwal` baru memiliki kolom `id`, `users_id`, `jenis_kegiatan`, `tanggal` (`DATE`), `lokasi`, `keterangan`. Jam acara `'08.00 - 11.30 WIB'` pada [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L123) masih di-*hardcode*. |
| [Api/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/JadwalController.php) & [Kader/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/JadwalController.php) | **Belum Ada Trigger Push** | Ketika Kader menambahkan atau mengubah jadwal (baik dari aplikasi Mobile maupun Web), server hanya menyimpan ke MySQL tanpa mengirim notifikasi apa pun ke HP Orang Tua. *(Catatan audit: validasi tanggal di Web memakai `after:today` sedangkan di API memakai `after_or_equal:today` — perlu diperhatikan saat sinkronisasi).* |
| [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) | **Badge Tanpa Status Baca** | `notif_count` selalu menghitung total `Jadwal::where('tanggal', '>=', today)->count()` sehingga angka *badge* tidak berkurang meski pengguna sudah membuka halaman Notifikasi. |
| [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) & [routes/console.php](file:///d:/laragon/www/prevanta/routes/console.php) | **Belum Ada Endpoint Token & Cron Reminder** | Belum ada endpoint registrasi/cabut `fcm_token` perangkat, belum ada tabel `user_device_tokens` & `jadwal_notification_logs`, dan scheduler baru menjalankan `model:prune` untuk OTP. |
| [composer.json](file:///d:/laragon/www/prevanta/composer.json) | **Laravel 13.17 + PHP 8.5** | Belum ada integrasi FCM HTTP v1. Perlu memilih pendekatan yang 100% stabil di Laravel 13 & PHP 8.5 tanpa konflik dependensi. |

---

## 2. Arsitektur Solusi: Hybrid Real-Time Push (FCM HTTP v1) + Local Scheduled Reminder

Agar Prevanta memiliki pengalaman pop-up **real-time seperti WhatsApp** sekaligus **handal sebagai pengingat acara Posyandu meski sinyal di desa/rumah sedang tidak stabil**, arsitektur yang direkomendasikan adalah **Hybrid (FCM HTTP v1 + Local Scheduled Notifications)**.

### 2.1. Perbandingan Pendekatan Arsitektur

| Pendekatan | Real-Time saat App Ditutup (ala WhatsApp)? | Tetap Bunyi Saat HP Offline di Hari-H? | Suara Kustom? | Rekomendasi |
| :--- | :---: | :---: | :---: | :--- |
| Polling API Berkala | Tidak (boros baterai & dimatikan OS) | Tidak | Ya | Tidak disarankan |
| Local Notification Saja | Tidak (baru tahu jadwal baru setelah buka app) | Ya | Ya | Kurang untuk skenario real-time |
| FCM Push Saja | Ya (hitungan detik) | Tidak (jika pagi Hari-H tidak ada sinyal/kuota) | Ya | Bagus, tapi rawan saat offline |
| **Hybrid: FCM HTTP v1 + Local Scheduled** | **Ya (hitungan detik seperti WhatsApp)** | **Ya (dijadwalkan lokal di perangkat)** | **Ya (Android & iOS)** | **Dipilih (Standar Produksi)** |

### 2.2. Pembagian Peran Dua Pilar & Pencegahan Notifikasi Ganda

1. **Pilar 1 — Real-Time Push via Firebase Cloud Messaging (FCM HTTP v1):**
   - **Pemicu 1 (Instan / Real-Time):** Saat Kader membuat jadwal baru, mengubah jadwal (tanggal/jam/lokasi), atau membatalkan jadwal — baik melalui **Web (`Kader\JadwalController`)** maupun **Mobile (`Api\JadwalController`)** — backend Laravel langsung mengirim push notification via **FCM HTTP v1** ke seluruh perangkat Orang Tua aktif.
   - **Pemicu 2 (Pengingat Terpusat / Server Backup):** Artisan Command `jadwal:send-reminders` berjalan melalui Laravel Scheduler untuk mengirim pengingat H-3, H-1, dan Hari-H kepada perangkat Orang Tua yang jarang membuka aplikasi.
   - **Keunggulan Implementasi Backend (`FcmHttpV1Service` Zero-Dependency):**
     - Alih-alih menambah paket Composer berat yang berisiko konflik dengan **Laravel 13.17 & PHP 8.5**, kita membangun `App\Services\FcmHttpV1Service` secara *native* menggunakan fungsi standar PHP `openssl_sign` (RS256 JWT untuk Google Service Account) + Laravel `Cache` (menyimpan *access token* OAuth2 selama 55 menit) + Laravel `Http::withToken()->post()` ke `https://fcm.googleapis.com/v1/projects/{project_id}/messages:send`.
     - **Keuntungan:** Nol dependensi Composer baru, sangat ringan, 100% kompatibel Laravel 13/PHP 8.5, mudah diuji dengan `Http::fake()` di PHPUnit, dan tetap bekerja **langsung dari server Laragon lokal** tanpa membutuhkan domain publik atau *ngrok* (karena Laravel hanya mengirim request HTTPS keluar ke server Google).
     - *(Alternatif opsional: `kreait/laravel-firebase` tetap dapat digunakan jika tim menginginkan SDK resmi penuh).*

2. **Pilar 2 — Local Scheduled Reminder (`flutter_local_notifications` + `timezone`):**
   - Setiap kali Orang Tua membuka Dashboard/Notifikasi, melakukan *pull-to-refresh*, atau saat perangkat menerima pesan FCM baru, `LocalReminderService` menyinkronkan jadwal mendatang ke alarm notifikasi lokal HP (`zonedSchedule`) dengan zona waktu `Asia/Jakarta` (atau zona waktu lokal HP via `flutter_timezone`).
   - **Tetap hidup setelah HP restart** berkat `ScheduledNotificationBootReceiver` (`RECEIVE_BOOT_COMPLETED`).
   - **Tetap berbunyi walaupun HP sedang offline** (tanpa kuota/Wi-Fi) di pagi Hari-H Posyandu.

3. **Strategi Anti-Dobel (*Deterministic ID & Deduplication*):**
   - Setiap notifikasi memiliki **ID deterministik**: `notifId = (jadwalId * 10) + stageCode`:
     - `0` = Jadwal Baru / Update Real-Time
     - `1` = Reminder H-3 (08:00 WIB)
     - `2` = Reminder H-1 Malam (19:00 WIB)
     - `3` = Reminder Hari-H Pagi (06:30 WIB / 2 jam sebelum mulai)
   - Di **Backend**, tabel `jadwal_notification_logs` memiliki *unique index* `(jadwal_id, event_type, scheduled_for_date)` sehingga cron/scheduler tidak akan pernah mengirim pengingat yang sama dua kali.
   - Di **Mobile**, ketika push FCM reminder (`stageCode` 1/2/3) tiba di perangkat, aplikasi menggunakan `notifId` yang sama (menggantikan/membatalkan jadwal lokal yang identik) dan mencatat `shown_notif_keys` di `SharedPreferences` agar pengguna tidak pernah melihat 2 pop-up untuk pengingat yang sama.

### 2.3. Diagram Arsitektur End-to-End

```mermaid
flowchart TD
    subgraph KaderLayer["Aksi Kader (Web & Mobile)"]
        KaderWeb["Web Prevanta\nKader/JadwalController"]
        KaderMob["Mobile Prevanta\nApi/JadwalController"]
    end

    subgraph BackendLaravel["Backend Laravel 13 (d:/laragon/www/prevanta)"]
        DB[("MySQL Database\n- jadwal (+ waktu)\n- user_device_tokens\n- jadwal_notification_logs")]
        Sched["Laravel Scheduler\nphp artisan jadwal:send-reminders\n(06:30, 08:00, 19:00 WIB)"]
        NotifSvc["JadwalNotificationService\n(Filter Role orang_tua,\nCek Preferensi & Anti-Duplikat)"]
        FcmSvc["FcmHttpV1Service\n(OAuth2 JWT RS256 +\nCache Token 55 mnt)"]
    end

    GoogleFCM["Google FCM HTTP v1 API\n(Android & iOS APNs)"]

    subgraph MobileOrtu["Aplikasi Mobile Orang Tua (prevanta_mobile)"]
        FCMClient["FirebaseMessaging\n(Token Sync, onMessage,\nBackground & InitialMessage)"]
        LocalSvc["LocalReminderService\n(flutter_local_notifications\n+ Timezone + Boot Receiver)"]
        Channels["Android Notification Channels\n(Importance.max + Custom Sound\nres/raw/prevanta_chime.wav)"]
        Popup["Pop-Up Heads-Up Banner\n+ Lock Screen + Suara Kustom\n(Foreground / Background / Terminated)"]
        NotifUI["NotifikasiScreen + Highlight\n& Pengaturan Suara/Pengingat"]
    end

    KaderWeb -- "Tambah / Ubah Jadwal" --> DB
    KaderMob -- "POST/PUT /api/kader/jadwal" --> DB
    KaderWeb --> NotifSvc
    KaderMob --> NotifSvc
    Sched --> NotifSvc
    NotifSvc <--> DB
    NotifSvc --> FcmSvc
    FcmSvc -- "HTTPS POST v1/messages:send" --> GoogleFCM

    GoogleFCM -- "Real-Time Push (detik)" --> FCMClient
    FCMClient -- "Foreground / Sync" --> LocalSvc
    FCMClient -- "Background / Terminated (OS)" --> Channels
    LocalSvc -- "Offline-Safe H-3 / H-1 / Hari-H" --> Channels
    Channels --> Popup
    Popup -- "Ketuk Pop-Up (Deep Link)" --> NotifUI
    NotifUI -- "POST/PATCH /api/device-tokens" --> DB
```

### 2.4. Diagram Alur Real-Time & Penanganan Ketuk Notifikasi

```mermaid
sequenceDiagram
    participant K as Kader (Web/Mobile)
    participant API as Laravel Backend
    participant FCM as Google FCM HTTP v1
    participant OS as Android/iOS OS (HP Ortu)
    participant App as Prevanta Mobile (Ortu)

    Note over App,API: Saat Login / App Dibuka
    App->>OS: Minta Izin Notifikasi (Android 13+ / iOS)
    App->>FCM: Ambil FCM Token Perangkat
    App->>API: POST /api/device-tokens (token, platform, sound, preferences)
    App->>OS: Sync & Jadwalkan Reminder Lokal (H-3, H-1, Hari-H)

    Note over K,App: Skenario Real-Time (Seperti WhatsApp)
    K->>API: Simpan Jadwal Posyandu Baru
    API->>API: Simpan ke tabel jadwal + catat jadwal_notification_logs
    API->>FCM: Kirim Payload HTTP v1 (channel_id + custom sound + data jadwal_id)
    FCM-->>OS: Dorong Notifikasi Real-Time (< 3 detik)
    OS-->>OS: Tampilkan Pop-Up Heads-Up + Bunyikan Suara Kustom Prevanta!

    Note over OS,App: Saat Orang Tua Mengetuk Pop-Up
    OS->>App: Buka App + Payload { type, jadwal_id, route: /ortu/notifikasi }
    App->>App: Navigasi via navigatorKey -> NotifikasiScreen(highlightJadwalId)
    App->>API: Refresh daftar jadwal & perbarui status baca (badge lonceng)
```

---

## 3. Desain Pengalaman Pengguna (UX), Heads-Up Pop-Up, & Suara Kustom

### 3.1. Katalog Pemicu & Format Pesan Pop-Up Posyandu

Seluruh isi notifikasi dirancang **ramah orang tua**, ringkas di baris pertama (*lock screen*), menggunakan **`BigTextStyleInformation`** di Android agar detail lokasi & catatan tidak terpotong, serta **tidak menampilkan data medis sensitif anak** (NIK/status stunting) demi privasi di layar terkunci.

| Kode Event | Waktu Pemicu | Judul Pop-Up | Isi Pesan (*Body*) |
| :--- | :--- | :--- | :--- |
| `jadwal_baru` | **Real-Time** (saat Kader simpan jadwal) | `Jadwal Posyandu Baru` | `{jenis_kegiatan} akan diadakan pada {tanggal_label}, pukul {waktu_label} di {lokasi}. Yuk, catat tanggalnya!` |
| `jadwal_diubah` | **Real-Time** (saat Kader ubah tanggal/lokasi) | `Perubahan Jadwal Posyandu` | `Jadwal {jenis_kegiatan} diperbarui menjadi {tanggal_label}, pukul {waktu_label} di {lokasi}.` |
| `reminder_h3` | **H-3** pukul `08:00 WIB` | `3 Hari Lagi: Jadwal Posyandu` | `Jangan lupa, {jenis_kegiatan} di {lokasi} pada {tanggal_label} ({waktu_label}).` |
| `reminder_h1` | **H-1** pukul `19:00 WIB` *(malam sebelumnya)* | `Besok Ada Acara Posyandu!` | `Besok {tanggal_label} pukul {waktu_label} ada {jenis_kegiatan} di {lokasi}. Jangan lupa siapkan buku KMS ya, Bunda!` |
| `reminder_hari_h` | **Hari-H** pukul `06:30 WIB` *(atau 2 jam sebelum mulai)* | `Hari Ini: Waktunya ke Posyandu!` | `{jenis_kegiatan} dimulai pukul {waktu_label} di {lokasi}. Yuk, ajak si kecil untuk pantau tumbuh kembangnya!` |

### 3.2. Perilaku Heads-Up Pop-Up (Ala WhatsApp) di 3 Kondisi Aplikasi

Agar pop-up muncul melayang di bagian atas layar HP (*heads-up banner*) disertai getar & suara di semua kondisi aplikasi:

| Kondisi Aplikasi Saat Notifikasi Masuk | Mekanisme Teknis Android | Mekanisme Teknis iOS |
| :--- | :--- | :--- |
| **1. Foreground** *(App sedang terbuka)* | FCM tidak otomatis memunculkan banner saat app aktif → listener `FirebaseMessaging.onMessage` memanggil `flutter_local_notifications.show()` ke channel `Importance.max` + `Priority.high` agar pop-up tetap turun dari atas layar! | Memanggil `setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true)` saat inisialisasi. |
| **2. Background** *(App diminimize / buka WA lain)* | OS Android otomatis menampilkan heads-up pop-up berdasarkan `android.notification.channel_id` (channel sudah dibuat dengan `Importance.max`) & `sound` dari payload FCM. | APNs otomatis menampilkan banner & memutar file `.wav` dari `aps.sound`. |
| **3. Terminated** *(App ditutup / *swipe away*)* | OS Android tetap menampilkan heads-up pop-up & suara kustom via Google Play Services tanpa perlu membuka app. Saat diketuk, `getInitialMessage()` mengarahkan langsung ke `NotifikasiScreen`. | APNs menampilkan banner di *lock screen* & Notification Center; saat diketuk, app terbuka langsung ke `NotifikasiScreen`. |

### 3.3. Spesifikasi Teknis Suara Notifikasi Kustom (Android & iOS)

Menambahkan suara notifikasi kustom pada Android 8+ dan iOS memiliki aturan ketat yang **harus** dirancang dengan benar sejak awal agar tidak gagal di HP fisik maupun build *release*:

1. **Karakter & Format Audio yang Direkomendasikan:**
   - **Karakter Suara:** Nada *chime* / lonceng lembut yang hangat, mudah dikenali sebagai Prevanta, namun tidak mengagetkan bayi yang sedang tidur.
   - **Durasi & Ukuran:** **2–4 detik**, mono/stereo 44.1 kHz, ukuran file **`< 100 KB`** (maksimal mutlak iOS APNs adalah 30 detik).
   - **Format Lintas-Platform Terbaik:** **`.wav` (16-bit PCM)** — dapat diputar mulus secara native oleh **Android `res/raw/` sekaligus iOS APNs** tanpa perlu konversi berbeda! *(Android juga mendukung `.mp3`/`.ogg`, sedangkan iOS mensyaratkan `.wav`, `.caf`, atau `.aiff`)*.
   - **Penamaan File Wajib:** Huruf kecil, angka, dan *underscore* saja (tanpa spasi/strip/huruf besar), contoh:
     - `prevanta_chime.wav` *(Default — Lonceng Lembut Prevanta)*
     - `prevanta_melody.wav` *(Pilihan 2 — Melodi Posyandu)*

2. **Pola Multi-Channel Android (Solusi Kunci Permanen Android 8+ / API 26+):**
   > [!WARNING]
   > **Aturan Penting Android 8+:** Setelah sebuah *Notification Channel* dibuat di sistem Android, properti **suara (`sound`) dan tingkat kepentingan (`importance`) terkunci oleh OS** dan tidak bisa diubah secara programatik oleh aplikasi.
   >
   > Oleh karena itu, Prevanta menggunakan **Channel ID terpisah per preset suara** (pola standar yang dipakai WhatsApp & Telegram):

   | Preset Pilihan User | Android Channel ID | File Audio Android (`res/raw/`) | File Audio iOS (`ios/Runner/`) | Importance & Pop-Up |
   | :--- | :--- | :--- | :--- | :--- |
   | **Lonceng Lembut Prevanta** *(Default)* | `prevanta_posyandu_chime_v1` | `prevanta_chime` *(tanpa ekstensi)* | `prevanta_chime.wav` *(dengan ekstensi)* | `Importance.max` + Getar + Banner |
   | **Melodi Posyandu** | `prevanta_posyandu_melody_v1` | `prevanta_melody` *(tanpa ekstensi)* | `prevanta_melody.wav` *(dengan ekstensi)* | `Importance.max` + Getar + Banner |
   | **Nada Standar HP** | `prevanta_posyandu_default_v1` | *(System default notification sound)* | `default` | `Importance.max` + Getar + Banner |

   - Seluruh 3 channel dibuat otomatis saat startup aplikasi (`NotificationChannelService.ensureChannelsCreated()`).
   - Ketika user mengganti pilihan suara di halaman Pengaturan Notifikasi:
     1. Preferensi disimpan ke `SharedPreferences` dan disinkronkan ke backend (`PATCH /api/device-tokens/preferences`).
     2. Backend Laravel akan membaca kolom `preferred_sound` per perangkat saat mengirim FCM HTTP v1 sehingga `channel_id` dan `sound` yang dikirim selalu sesuai pilihan masing-masing Orang Tua!
     3. Pengingat lokal yang sudah terjadwal otomatis di-*reschedule* ulang ke channel baru.

3. **Proteksi Build Release Android (`keep.xml`):**
   - Pada mode *release* dengan *resource shrinking*, Gradle dapat menganggap file di `res/raw/` "tidak terpakai di kode Java/Kotlin" lalu menghapusnya.
   - Wajib membuat file `android/app/src/main/res/raw/keep.xml`:
     ```xml
     <?xml version="1.0" encoding="utf-8"?>
     <resources xmlns:tools="http://schemas.android.com/tools"
         tools:keep="@raw/prevanta_chime,@raw/prevanta_melody" />
     ```

4. **Ikon Status Bar Monokrom Android (`ic_stat_prevanta`):**
   - Android mengharuskan ikon kecil (*small icon*) di status bar & pop-up berupa **siluet putih dengan latar transparan** (`drawable/ic_stat_prevanta.png`). Jika langsung memakai `ic_launcher` berwarna, sistem Android akan merendernya menjadi kotak/lingkaran putih solid. Warna aksen lingkaran ikon diset ke `AppColors.primaryDark` (`#A63A55`).

### 3.4. Penyempurnaan UI Mobile (Selaras Tema Prevanta Existing)

Desain halaman [notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) yang sudah dibangun rekan tim **dipertahankan sepenuhnya** dan disempurnakan secara non-destruktif:

1. **Dialog Pra-Izin Sopan (*Soft Pre-Prompt*):**
   - Muncul 1 kali secara kontekstual setelah Orang Tua masuk ke Dashboard (`AnakkuScreen`) — bukan tiba-tiba saat Splash Screen.
   - Pesan ramah: *"Aktifkan Pengingat Posyandu — Terima pop-up pengingat jadwal imunisasi, penimbangan, dan kegiatan posyandu secara langsung agar tidak terlewat."* dengan tombol **`Aktifkan Notifikasi`** dan **`Nanti Saja`**.
2. **Tombol Pengaturan Pengingat & Suara di `NotifikasiScreen` (dan Pintasan di `ProfilOrangTuaScreen`):**
   - Menambahkan tombol ikon pengaturan (`Icons.tune_rounded`) di sebelah tombol *Refresh* pada `AppBar` `NotifikasiScreen` yang membuka **Bottom Sheet / Halaman Pengaturan Notifikasi**:
     - **Banner Status Izin OS:** Menampilkan status *Aktif* (hijau) atau *Nonaktif* (amber) + tombol cepat buka Pengaturan Sistem HP jika sebelumnya ditolak.
     - **Toggle Pengingat:**
       - `Jadwal Baru & Perubahan (Real-Time)` — default `ON`
       - `Pengingat 3 Hari Sebelum Acara (H-3)` — default `ON`
       - `Pengingat Malam Sebelum Acara (H-1, 19:00)` — default `ON`
       - `Pengingat Pagi Hari-H (06:30 WIB)` — default `ON`
     - **Pemilih Suara Notifikasi Kustom:** 3 opsi radio bergaya kartu lembut (*Lonceng Lembut Prevanta*, *Melodi Posyandu*, *Nada Standar HP*) lengkap dengan tombol **`Tes Pop-Up & Suara`** agar Orang Tua bisa langsung melihat pop-up dan mendengar suaranya saat itu juga!
     - **Panduan Singkat Anti-Tertunda (Baterai OEM):** Kartu info opsional untuk HP Xiaomi/Oppo/Vivo agar pengguna tahu cara memastikan notifikasi tidak ditahan mode hemat baterai.
3. **Highlight Kartu Jadwal & Badge Akurat:**
   - Saat pop-up diketuk, `NotifikasiScreen` menerima argumen `highlightJadwalId`, otomatis menyorot kartu jadwal tersebut dengan bingkai aksen `AppColors.primary` selama beberapa detik.
   - Menyimpan `last_opened_notifikasi_at` / ID jadwal yang telah dilihat agar *badge* angka di lonceng Dashboard lebih akurat dan responsif.

---

## 4. Desain Database & Kontrak REST API (Backend Laravel `prevanta`)

### 4.1. Skema Migrasi Database Baru

#### A. Tabel `user_device_tokens` (Multi-Perangkat & Preferensi Suara)
Satu akun orang tua dapat login di lebih dari satu HP (misalnya HP Ibu dan HP Ayah). Menyimpan token pada tabel terpisah jauh lebih fleksibel dibandingkan satu kolom di tabel `users`.

| Kolom | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `bigIncrements` | Primary key. |
| `users_id` | `unsignedBigInteger` (FK → `users.id` cascade) | Pemilik sesi perangkat. |
| `fcm_token` | `string(255)` `unique` | Token registrasi FCM perangkat. |
| `platform` | `string(20)` (`android` / `ios` / `web`) | Platform untuk menentukan format payload FCM (`android` vs `apns`). |
| `device_name` | `string(100)` `nullable` | Nama perangkat (contoh: `Samsung A54`, `Android Emulator`). |
| `preferred_sound` | `string(40)` default `'prevanta_chime'` | Pilihan preset suara (`prevanta_chime`, `prevanta_melody`, `default`). |
| `reminder_preferences` | `json` `nullable` | Contoh: `{"realtime":true,"h3":true,"h1":true,"hari_h":true}`. |
| `is_active` | `boolean` default `true` | Otomatis `false` saat logout atau saat FCM mengembalikan error `UNREGISTERED`. |
| `last_used_at` | `timestamp` `nullable` | Diperbarui setiap login/sync token. |
| `created_at`, `updated_at` | `timestamps` | Audit waktu. |

#### B. Tabel `jadwal_notification_logs` (Audit & Anti-Duplikat)

| Kolom | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `bigIncrements` | Primary key. |
| `jadwal_id` | `unsignedBigInteger` (FK → `jadwal.id` cascade) | Jadwal Posyandu terkait. |
| `event_type` | `string(30)` | `created`, `updated`, `reminder_h3`, `reminder_h1`, `reminder_hari_h`. |
| `scheduled_for_date` | `date` | Tanggal pemicuan (WIB), dikombinasikan menjadi **unique key** `(jadwal_id, event_type, scheduled_for_date)` untuk mencegah pengiriman ganda. |
| `sent_count` | `unsignedInteger` default `0` | Jumlah perangkat yang sukses menerima push. |
| `failed_count` | `unsignedInteger` default `0` | Jumlah token gagal / *unregistered*. |
| `sent_at` | `timestamp` `nullable` | Waktu eksekusi pengiriman. |

#### C. Pembaruan Opsional (Direkomendasikan): Kolom Jam di Tabel `jadwal`

| Kolom Baru | Tipe | Keterangan |
| :--- | :--- | :--- |
| `waktu_mulai` | `time` `nullable` default `'08:00:00'` | Menggantikan *hardcode* `'08.00 - 11.30 WIB'` di [AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php#L123). |
| `waktu_selesai` | `time` `nullable` default `'11:30:00'` | Opsional; jika kosong, fallback tampilan `'08.00 - 11.30 WIB'` agar 100% *backward-compatible* dengan data jadwal lama. |

### 4.2. Kontrak Endpoint REST API Baru ([routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php))

| Method & URL | Middleware | Fungsi & Payload |
| :--- | :--- | :--- |
| `POST /api/device-tokens` | `auth:sanctum` | Registrasi atau *upsert* token FCM perangkat milik user aktif (`fcm_token`, `platform`, `device_name`, `preferred_sound`, `reminder_preferences`). Jika token sebelumnya tertaut ke user lain di HP yang sama, otomatis berpindah kepemilikan ke user yang baru login. |
| `PATCH /api/device-tokens/preferences` | `auth:sanctum` | Memperbarui `preferred_sound` & `reminder_preferences` untuk token perangkat aktif tanpa perlu login ulang. |
| `DELETE /api/device-tokens` | `auth:sanctum` | Menghapus/menonaktifkan `fcm_token` perangkat saat user menekan **Keluar (Logout)** agar HP tidak lagi menerima notifikasi akun sebelumnya. |
| `POST /api/ortu/notifikasi/test` | `auth:sanctum`, `role:orang_tua`, `throttle:5,1` | *(Opsional / Uji End-to-End)* Mengirim 1 push FCM percobaan ke perangkat user yang sedang login untuk menguji jalur Laravel → FCM → Pop-Up + Suara Kustom. |

### 4.3. Contoh Payload FCM HTTP v1 (Real-Time Pop-Up + Suara Kustom)

```json
{
  "message": {
    "token": "<USER_DEVICE_FCM_TOKEN>",
    "notification": {
      "title": "Besok Ada Acara Posyandu!",
      "body": "Besok Kamis, 3 Desember 2026 pukul 08.00 - 11.30 WIB ada Bulan Imunisasi & Pembagian Vitamin A di Puskesmas Pembantu Sukamaju."
    },
    "data": {
      "type": "reminder_h1",
      "jadwal_id": "12",
      "notif_id": "122",
      "notif_key": "jadwal_12_reminder_h1_2026-12-02",
      "route": "/ortu/notifikasi",
      "jenis_kegiatan": "Bulan Imunisasi & Pembagian Vitamin A",
      "tanggal": "2026-12-03",
      "waktu_label": "08.00 - 11.30 WIB",
      "lokasi": "Puskesmas Pembantu Sukamaju"
    },
    "android": {
      "priority": "HIGH",
      "ttl": "86400s",
      "notification": {
        "channel_id": "prevanta_posyandu_chime_v1",
        "sound": "prevanta_chime",
        "icon": "ic_stat_prevanta",
        "color": "#A63A55",
        "click_action": "FLUTTER_NOTIFICATION_CLICK",
        "default_vibrate_timings": true
      }
    },
    "apns": {
      "headers": {
        "apns-priority": "10"
      },
      "payload": {
        "aps": {
          "alert": {
            "title": "Besok Ada Acara Posyandu!",
            "body": "Besok Kamis, 3 Desember 2026 pukul 08.00 - 11.30 WIB ada Bulan Imunisasi & Pembagian Vitamin A di Puskesmas Pembantu Sukamaju."
          },
          "sound": "prevanta_chime.wav",
          "badge": 1,
          "mutable-content": 1
        }
      }
    }
  }
}
```

### 4.4. Konfigurasi Lingkungan Backend (`.env` & `config/services.php`)

```env
# Konfigurasi Firebase Cloud Messaging HTTP v1 (Prevanta)
FCM_ENABLED=true
FCM_PROJECT_ID=prevanta-posyandu-xxxxx
FCM_CREDENTIALS_PATH=storage/app/firebase/service-account.json
```

> [!CAUTION]
> File `storage/app/firebase/service-account.json` berisi *private key* Google Cloud. File ini **wajib ditambahkan ke `.gitignore`** dan tidak boleh pernah di-*commit* ke repositori Git!

---

## 5. Konfigurasi Native Platform, Dependency, & Keamanan

### 5.1. Penambahan Dependency `pubspec.yaml` (`prevanta_mobile`)

```yaml
dependencies:
  firebase_core: ^5.1.0               # Inisialisasi Firebase (cek versi minor terbaru saat pub add)
  firebase_messaging: ^17.0.0         # Penerima Real-Time Push FCM (Foreground/Background/Terminated)
  flutter_local_notifications: ^18.0.0 # Pop-up Foreground, Channel Suara Kustom, & Reminder Lokal Offline
  timezone: ^0.10.0                   # Perhitungan TZDateTime akurat (Asia/Jakarta)
  flutter_timezone: ^4.1.0            # Deteksi zona waktu perangkat
```
*(Saat eksekusi Fase 2, jalankan `flutter pub add ...` agar Resolver Dart `3.13.1` otomatis memilih versi minor/patch stabil terbaru yang saling kompatibel.)*

### 5.2. Checklist Konfigurasi Android (`android/`)

1. **`applicationId` (Keputusan Sebelum Setup Firebase):**
   - Saat ini [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts#L19) memakai `applicationId = "com.example.prevanta_mobile"`.
   - Untuk pengembangan/skripsi dapat memakai ID tersebut, **atau** diganti terlebih dahulu ke ID unik (mis. `id.prevanta.mobile`) **sebelum** mengunduh `google-services.json` dari Firebase Console.
2. **Gradle Kotlin DSL (`android/app/build.gradle.kts` & `android/settings.gradle.kts`):**
   - Aktifkan plugin `id("com.google.gms.google-services")` (versi kompatibel AGP `9.1.0`).
   - Aktifkan *core library desugaring* (wajib agar `flutter_local_notifications` tidak error kompilasi):
     ```kotlin
     compileOptions {
         sourceCompatibility = JavaVersion.VERSION_17
         targetCompatibility = JavaVersion.VERSION_17
         isCoreLibraryDesugaringEnabled = true
     }
     dependencies {
         coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
     }
     ```
3. **`AndroidManifest.xml`:**
   - Tambahkan permissions:
     - `android.permission.INTERNET`
     - `android.permission.POST_NOTIFICATIONS` *(wajib Android 13+ / API 33+)*
     - `android.permission.VIBRATE`
     - `android.permission.RECEIVE_BOOT_COMPLETED` *(agar pengingat lokal tetap hidup setelah HP di-restart)*
   - Tambahkan `<meta-data>` default channel (`prevanta_posyandu_chime_v1`), default icon (`ic_stat_prevanta`), dan default color (`#A63A55`).
   - Daftarkan `<receiver>` `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver` dari `com.dexterous.flutterlocalnotifications`.
   - Gunakan `AndroidScheduleMode.inexactAllowWhileIdle` untuk pengingat lokal harian agar **bebas kendala penolakan izin `SCHEDULE_EXACT_ALARM` di Android 14+ & Google Play**.
4. **Aset Native Android:**
   - `android/app/google-services.json` (dari Firebase Console).
   - `android/app/src/main/res/raw/prevanta_chime.wav` & `prevanta_melody.wav`.
   - `android/app/src/main/res/raw/keep.xml`.
   - `android/app/src/main/res/drawable/ic_stat_prevanta.png` (ikon putih transparan).

### 5.3. Checklist Konfigurasi iOS (`ios/`)

1. Unduh `GoogleService-Info.plist` ke `ios/Runner/`.
2. Aktifkan capability **Push Notifications** & **Background Modes → Remote notifications** di Xcode (serta upload APNs Key `.p8` di Firebase Console jika menguji ke perangkat iPhone fisik).
3. Tambahkan `UNUserNotificationCenter.current().delegate = self` di [ios/Runner/AppDelegate.swift](file:///d:/laragon/www/prevanta_mobile/ios/Runner/AppDelegate.swift).
4. Bundel `prevanta_chime.wav` & `prevanta_melody.wav` di `ios/Runner/` (Copy Bundle Resources).

### 5.4. Keamanan, Privasi, & Stabilitas Multi-Akun

| Aspek | Mitigasi Teknis |
| :--- | :--- |
| **Multi-Akun di Satu HP** | Saat `AuthService.logout()` dipanggil (atau token `401`), app wajib memanggil `DELETE /api/device-tokens` dan `LocalReminderService.cancelAll()` agar akun berikutnya (mis. Kader atau orang tua lain) tidak menerima pengingat milik akun sebelumnya. |
| **Role-Scoping** | Hanya pengguna ber-role `orang_tua` yang disinkronkan pengingat acara Posyandu & menerima broadcast jadwal Posyandu secara default. |
| **Privasi Lock Screen** | Isi pop-up hanya mencantumkan informasi acara Posyandu (judul kegiatan, tanggal, jam, lokasi), tidak pernah mencantumkan NIK atau diagnosis gizi balita. |
| **Token Kadaluarsa / Uninstalled** | Jika Google FCM mengembalikan status `404 UNREGISTERED` atau `400 INVALID_ARGUMENT`, `FcmHttpV1Service` otomatis menonaktifkan token tersebut di `user_device_tokens` agar tidak memperlambat pengiriman berikutnya. |
| **Hemat Baterai OEM (Xiaomi/Oppo/Vivo)** | Menyediakan info ringkas di halaman Pengaturan Notifikasi mengenai izin *Autostart / Tanpa Pembatasan Baterai* jika pengguna mengalami keterlambatan pop-up pada perangkat tertentu. |

---

## 6. Daftar File yang Akan Dibuat & Diubah

### 6.1. Backend Laravel (`d:\laragon\www\prevanta`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | `database/migrations/2026_xx_xx_create_user_device_tokens_table.php` | **Baru** | Tabel penyimpanan FCM token multi-perangkat, `preferred_sound`, dan `reminder_preferences`. |
| 2 | `database/migrations/2026_xx_xx_create_jadwal_notification_logs_table.php` | **Baru** | Tabel log pengiriman & unique guard anti-duplikat per `(jadwal_id, event_type, scheduled_for_date)`. |
| 3 | `database/migrations/2026_xx_xx_add_waktu_to_jadwal_table.php` | **Baru** *(Opsional)* | Tambahan kolom opsional `waktu_mulai` & `waktu_selesai` (default `08:00`–`11:30`). |
| 4 | `app/Models/UserDeviceToken.php` & `app/Models/JadwalNotificationLog.php` | **Baru** | Model Eloquent dengan relasi ke `Users` dan `Jadwal`. |
| 5 | [app/Models/Users.php](file:///d:/laragon/www/prevanta/app/Models/Users.php) & [app/Models/Jadwal.php](file:///d:/laragon/www/prevanta/app/Models/Jadwal.php) | **Edit** | Menambahkan relasi `deviceTokens()`, `notificationLogs()`, dan `fillable` jam (jika opsi kolom jam disetujui). |
| 6 | `config/services.php` & `.env.example` | **Edit** | Menambahkan konfigurasi `services.fcm` (`enabled`, `project_id`, `credentials_path`). |
| 7 | `app/Services/FcmHttpV1Service.php` | **Baru** | Client FCM HTTP v1 *zero-dependency* (JWT RS256 via `openssl_sign`, cache OAuth2 token 55 mnt, pengiriman HTTP v1, auto-deactivate token `UNREGISTERED`). |
| 8 | `app/Services/JadwalNotificationService.php` | **Baru** | Orkestrator notifikasi acara Posyandu (`notifyJadwalCreated`, `notifyJadwalUpdated`, `sendScheduledReminders`) dengan mapping channel/sound per perangkat & log anti-duplikat. |
| 9 | `app/Jobs/SendJadwalPushJob.php` | **Baru** | Job pengiriman push agar response API Kader saat simpan jadwal tetap cepat (non-blocking) & mendukung retry otomatis. |
| 10 | `app/Console/Commands/SendJadwalRemindersCommand.php` | **Baru** | Command `php artisan jadwal:send-reminders` untuk mengirim pengingat H-3, H-1, dan Hari-H sesuai jam WIB. |
| 11 | [routes/console.php](file:///d:/laragon/www/prevanta/routes/console.php) | **Edit** | Mendaftarkan jadwal eksekusi `jadwal:send-reminders` pada jam `06:30`, `08:00`, dan `19:00` WIB (`Asia/Jakarta`). |
| 12 | `app/Http/Controllers/Api/DeviceTokenController.php` | **Baru** | Controller untuk `POST /api/device-tokens`, `PATCH /api/device-tokens/preferences`, `DELETE /api/device-tokens`, dan `POST /api/ortu/notifikasi/test`. |
| 13 | [app/Http/Controllers/Api/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/JadwalController.php) & [app/Http/Controllers/Kader/JadwalController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Kader/JadwalController.php) | **Edit** | Memicu `JadwalNotificationService` saat jadwal baru dibuat atau diperbarui, baik dari Mobile maupun Web. |
| 14 | [app/Http/Controllers/Api/AnakkuController.php](file:///d:/laragon/www/prevanta/app/Http/Controllers/Api/AnakkuController.php) & [routes/api.php](file:///d:/laragon/www/prevanta/routes/api.php) | **Edit** | Menampilkan jam dinamis (dengan fallback `08.00 - 11.30 WIB`) dan mendaftarkan route device token & test notifikasi. |
| 15 | `tests/Feature/Api/DeviceTokenAndJadwalNotificationTest.php` | **Baru** | Feature Test PHPUnit (memakai `Http::fake()`): registrasi/update/hapus token, trigger push saat Kader buat jadwal, anti-duplikat scheduler H-3/H-1/Hari-H, dan auto-deactivate token mati. |

### 6.2. Mobile Flutter (`d:\laragon\www\prevanta_mobile`)

| No | Path File | Status | Deskripsi Perubahan |
| :--- | :--- | :--- | :--- |
| 1 | [pubspec.yaml](file:///d:/laragon/www/prevanta_mobile/pubspec.yaml) | **Edit** | Menambahkan `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, `flutter_timezone`. |
| 2 | [android/settings.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/settings.gradle.kts) & [android/app/build.gradle.kts](file:///d:/laragon/www/prevanta_mobile/android/app/build.gradle.kts) | **Edit** | Menambahkan plugin `google-services` + `isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs:2.1.4`. |
| 3 | [android/app/src/main/AndroidManifest.xml](file:///d:/laragon/www/prevanta_mobile/android/app/src/main/AndroidManifest.xml) | **Edit** | Izin `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, metadata channel default FCM, dan boot receivers. |
| 4 | `android/app/google-services.json`, `res/raw/prevanta_chime.wav`, `res/raw/prevanta_melody.wav`, `res/raw/keep.xml`, `res/drawable/ic_stat_prevanta.png` | **Baru** | Konfigurasi Firebase Android, aset suara kustom, proteksi R8, dan ikon monokrom status bar. |
| 5 | `ios/Runner/GoogleService-Info.plist`, `ios/Runner/prevanta_chime.wav`, [ios/Runner/AppDelegate.swift](file:///d:/laragon/www/prevanta_mobile/ios/Runner/AppDelegate.swift), [ios/Runner/Info.plist](file:///d:/laragon/www/prevanta_mobile/ios/Runner/Info.plist) | **Baru / Edit** | Kesiapan notifikasi & suara kustom pada platform iOS. |
| 6 | `lib/core/config/notification_config.dart` | **Baru** | Konstanta Channel ID, preset suara (`NotificationSoundPreset`), perhitungan deterministic notification ID, dan formatter teks pop-up. |
| 7 | `lib/core/services/notification_preference_service.dart` | **Baru** | Manajemen preferensi pengingat (`realtime`, `h3`, `h1`, `hari_h`), suara terpilih, `shown_notif_keys`, dan `last_seen_jadwal_ids` via `SharedPreferences`. |
| 8 | `lib/core/services/local_reminder_service.dart` | **Baru** | Inisialisasi `flutter_local_notifications`, pembuatan 3 Android Channel, render pop-up foreground (`BigTextStyle`), penjadwalan `zonedSchedule` (H-3/H-1/Hari-H), tes pop-up & suara, dan `cancelAll()`. |
| 9 | `lib/core/services/push_notification_service.dart` | **Baru** | Inisialisasi Firebase + FCM (`@pragma('vm:entry-point')` background handler), request permission, sinkronisasi `fcm_token` ke API Laravel, `onMessage`, `onMessageOpenedApp`, & `getInitialMessage` deep-link router. |
| 10 | [lib/core/config/api_config.dart](file:///d:/laragon/www/prevanta_mobile/lib/core/config/api_config.dart) | **Edit** | Menambahkan endpoint `deviceTokens`, `deviceTokenPreferences`, dan `ortuNotifikasiTest`. |
| 11 | [lib/main.dart](file:///d:/laragon/www/prevanta_mobile/lib/main.dart) & [lib/app/app.dart](file:///d:/laragon/www/prevanta_mobile/lib/app/app.dart) | **Edit** | `WidgetsFlutterBinding.ensureInitialized()`, init notification services, dan pasang global `navigatorKey` pada `MaterialApp`. |
| 12 | [lib/features/auth/service/auth_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/auth/service/auth_service.dart) | **Edit** | Sinkronisasi token FCM setelah `login()` / `restoreSession()` serta hapus token & batalkan pengingat lokal saat `logout()` / sesi `401`. |
| 13 | [lib/features/orang_tua/screens/anakku.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/anakku.dart) & [lib/features/orang_tua/service/notifikasi_service.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/service/notifikasi_service.dart) | **Edit** | Menampilkan soft pre-prompt izin notifikasi, auto-sync jadwal mendatang ke `LocalReminderService`, dan pembaruan badge. |
| 14 | [lib/features/orang_tua/screens/notifikasi.dart](file:///d:/laragon/www/prevanta_mobile/lib/features/orang_tua/screens/notifikasi.dart) & `lib/features/orang_tua/widgets/notifikasi_settings_sheet.dart` | **Edit / Baru** | Menambahkan ikon Pengaturan Notifikasi, Bottom Sheet pilihan suara kustom + toggle H-3/H-1/Hari-H + tombol **"Tes Pop-Up & Suara"**, serta highlight kartu jadwal saat dibuka dari ketukan pop-up. |
| 15 | `test/core/services/notification_reminder_test.dart` | **Baru** | Unit test deterministic ID, perhitungan waktu pengingat H-3/H-1/Hari-H (`Asia/Jakarta`), mapping channel & suara kustom, deduplikasi, dan widget test Bottom Sheet Pengaturan Notifikasi. |

---

## 7. Task Board Eksekusi (Step-by-Step)

### Fase 0: Prasyarat Firebase Console & Aset Audio Kustom
- [ ] **Step 0.1:** Tentukan `applicationId` final (`com.example.prevanta_mobile` atau ID kustom seperti `id.prevanta.mobile`).
- [ ] **Step 0.2:** Buat / pilih proyek di **Firebase Console**, daftarkan Android App, unduh `google-services.json` ke `prevanta_mobile/android/app/`.
- [ ] **Step 0.3:** Generate **Service Account Private Key (JSON)** di *Firebase Console → Project Settings → Service Accounts*, simpan di `prevanta/storage/app/firebase/service-account.json`, pastikan masuk `.gitignore`, dan isi `.env` Laravel.
- [ ] **Step 0.4:** Siapkan 2 aset audio kustom (`.wav`, 2–4 detik, `< 100 KB`: `prevanta_chime.wav` & `prevanta_melody.wav`) serta ikon notifikasi monokrom putih transparan `ic_stat_prevanta.png`.

### Fase 1: Backend Laravel (`d:\laragon\www\prevanta`)
- [ ] **Step 1.1:** Buat migrasi & model `UserDeviceToken`, `JadwalNotificationLog`, serta (opsional) kolom `waktu_mulai` & `waktu_selesai` pada tabel `jadwal`, lalu jalankan `php artisan migrate`.
- [ ] **Step 1.2:** Bangun `FcmHttpV1Service` (OAuth2 JWT RS256 + Cache + HTTP v1) dan `JadwalNotificationService` + `SendJadwalPushJob`.
- [ ] **Step 1.3:** Buat `Api\DeviceTokenController` dan daftarkan endpoint di `routes/api.php`.
- [ ] **Step 1.4:** Hubungkan trigger push otomatis pada `Api\JadwalController` (`store`, `update`) dan `Kader\JadwalController` (`store`).
- [ ] **Step 1.5:** Buat Command `jadwal:send-reminders`, daftarkan di `routes/console.php`, lalu jalankan Feature Test PHPUnit & Pint:
  ```bash
  php artisan test --compact tests/Feature/Api/DeviceTokenAndJadwalNotificationTest.php
  vendor/bin/pint --dirty --format agent
  ```

### Fase 2: Konfigurasi Native & Core Notification Services (`d:\laragon\www\prevanta_mobile`)
- [ ] **Step 2.1:** Pasang dependency di `pubspec.yaml`, aktifkan `coreLibraryDesugaring` + `google-services` di Gradle, perbarui `AndroidManifest.xml`, dan salin aset `res/raw/` + `keep.xml` + `ic_stat_prevanta.png`.
- [ ] **Step 2.2:** Bangun `notification_config.dart`, `notification_preference_service.dart`, `local_reminder_service.dart`, dan `push_notification_service.dart`.
- [ ] **Step 2.3:** Perbarui `main.dart` (inisialisasi Firebase & background handler) dan `app.dart` (`navigatorKey` + `onGenerateRoute` untuk argumen `highlightJadwalId`).

### Fase 3: Integrasi Lifecycle, Sync Jadwal, & UI Pengaturan Suara (`d:\laragon\www\prevanta_mobile`)
- [ ] **Step 3.1:** Integrasikan registrasi & pencabutan `fcm_token` + `cancelAll()` lokal pada `auth_service.dart` (`login`, `restoreSession`, `logout`, `401`).
- [ ] **Step 3.2:** Integrasikan soft pre-prompt izin notifikasi & auto-sync reminder lokal pada `anakku.dart` dan `notifikasi_service.dart`.
- [ ] **Step 3.3:** Tambahkan Bottom Sheet Pengaturan Pengingat & Suara Kustom (`notifikasi_settings_sheet.dart`) + tombol **Tes Pop-Up & Suara** + animasi *highlight* kartu pada `notifikasi.dart`.

### Fase 4: Pengujian Otomatis & Verifikasi End-to-End (7 Skenario Real-World)
- [ ] **Step 4.1:** Buat dan jalankan unit/widget test & static analysis:
  ```bash
  flutter analyze
  flutter test test/core/services/notification_reminder_test.dart
  ```
- [ ] **Step 4.2:** Uji manual pada **HP Android Fisik / Emulator ber-Google Play Services** yang terhubung ke Laragon lokal:
  1. **Uji Tes Lokal Instan:** Tekan tombol *"Tes Pop-Up & Suara"* di Pengaturan Notifikasi → pop-up heads-up turun dari atas layar & suara kustom Prevanta berbunyi.
  2. **Uji Real-Time Foreground:** Orang Tua membuka aplikasi → Kader menambah jadwal baru dari Web/HP lain → pop-up heads-up + suara kustom muncul dalam < 3 detik.
  3. **Uji Real-Time Background:** Orang Tua membuka aplikasi lain (mis. WhatsApp) → Kader menambah jadwal baru → pop-up heads-up Prevanta muncul di atas layar beserta suara kustom.
  4. **Uji Real-Time Terminated & Lock Screen:** Tutup (*swipe away*) aplikasi Prevanta & kunci layar HP → Kader menambah jadwal baru → notifikasi muncul di *lock screen* dengan suara kustom → saat diketuk, aplikasi langsung terbuka ke halaman `Notifikasi` dengan kartu jadwal tersorot.
  5. **Uji Ganti Suara Kustom:** Ubah pilihan suara ke *Melodi Posyandu* → kirim ulang jadwal baru / tes → nada yang berbunyi berubah sesuai pilihan.
  6. **Uji Reminder Offline:** Matikan Wi-Fi/Data di HP → tunggu waktu pengingat lokal (diuji dengan jadwal +1 menit pada mode debug) → pop-up tetap muncul & berbunyi walau tanpa internet.
  7. **Uji Keamanan Logout Multi-Akun:** Logout dari akun Orang Tua A → login akun Kader / Orang Tua B → pastikan token lama terhapus dan tidak ada notifikasi nyasar.

---

## 8. Poin Keputusan & Konfirmasi Sebelum Eksekusi

Sebelum mulai masuk ke tahap implementasi (Fase 0–4), mohon konfirmasi 4 hal berikut agar pengerjaan tepat sasaran:

1. **Firebase Project & `applicationId` Android:**
   - Apakah tim sudah memiliki akun/proyek **Firebase Console**, dan apakah `applicationId` tetap memakai `com.example.prevanta_mobile` (untuk dev/uji coba) atau ingin diganti terlebih dahulu (misal `id.prevanta.mobile`) sebelum membuat konfigurasi `google-services.json`?
2. **Aset Suara Notifikasi Kustom:**
   - Apakah Anda sudah memiliki file audio nada notifikasi sendiri (`.wav`/`.mp3`, durasi 2–4 detik), atau ingin kami siapkan/generate 2 nada lonceng lembut orisinal bebas hak cipta (*Lonceng Lembut Prevanta* & *Melodi Posyandu*)?
3. **Penambahan Kolom Jam Acara (`waktu_mulai` & `waktu_selesai`) di Tabel `jadwal`:**
   - Saat ini jam acara `'08.00 - 11.30 WIB'` masih di-*hardcode* di backend. Apakah disetujui untuk menambahkan kolom opsional `waktu_mulai` & `waktu_selesai` pada tabel `jadwal` (dengan default `08:00`–`11:30` agar jadwal lama tetap aman)?
4. **Target Platform & Role Fase 1:**
   - Apakah implementasi `version 1.0` ini difokuskan untuk **role Orang Tua di Android terlebih dahulu** (dengan struktur kode siap iOS), atau apakah **Kader** juga perlu menerima notifikasi pengingat Hari-H?
