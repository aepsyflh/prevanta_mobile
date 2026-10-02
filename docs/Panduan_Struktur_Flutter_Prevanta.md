# Panduan Struktur Project Flutter Prevanta

## Panduan Internal Kelompok --- Flutter Mobile + Laravel API

> **Tujuan dokumen:** menjadi acuan bersama anggota kelompok dalam
> memahami, membuat, dan mempertahankan struktur project Flutter mobile
> Prevanta agar rapi, mudah dipelajari, dan sesuai dengan tingkat
> project mahasiswa yang semi-profesional --- tanpa membuat arsitektur
> menjadi terlalu kompleks seperti enterprise application.

------------------------------------------------------------------------

# 1. Gambaran Besar Project

Prevanta dikembangkan dalam dua aplikasi:

``` text
                    PREVANTA
                       │
          ┌────────────┴────────────┐
          │                         │
        WEBSITE                  MOBILE
        Laravel                  Flutter
          │                         │
          └────────── API ──────────┘
                       │
                       ↓
                    MySQL
```

Website menggunakan **Laravel**, sedangkan aplikasi mobile menggunakan
**Flutter**.

Database yang digunakan tetap merupakan database project Laravel/MySQL
yang sama. Flutter **tidak mengakses database MySQL secara langsung**.

Alur komunikasinya:

``` text
Flutter
   │
   │ HTTP Request
   ↓
Laravel API
   │
   ↓
Laravel Controller
   │
   ↓
Laravel Model
   │
   ↓
MySQL
```

Data kemudian dikembalikan:

``` text
MySQL
   ↓
Laravel Model
   ↓
Laravel Controller
   ↓
JSON Response
   ↓
Flutter
   ↓
Flutter Model
   ↓
Widget / Screen
```

## Prinsip penting

Flutter dan Laravel adalah **dua aplikasi berbeda**.

Model Laravel dan Model Flutter juga merupakan **dua hal yang berbeda**.

------------------------------------------------------------------------

# 2. Mengapa Flutter Tetap Membutuhkan Model?

Ini merupakan salah satu konsep utama yang harus dipahami seluruh
anggota kelompok.

Misalnya Laravel memiliki:

``` text
app/Models/Balita.php
```

Model tersebut hidup di sisi **server Laravel** dan berinteraksi dengan
database.

Flutter tidak dapat menggunakan class PHP tersebut secara langsung.

Laravel dan Flutter berkomunikasi melalui HTTP dan JSON.

Contoh Laravel mengirim:

``` json
{
  "id": 15,
  "nama": "Budi",
  "nik": "3509123456780001",
  "jenis_kelamin": "L"
}
```

Flutter dapat mengubah JSON tersebut menjadi:

``` dart
BalitaModel
```

Contoh sederhana:

``` dart
class BalitaModel {
  final int id;
  final String nama;
  final String nik;

  BalitaModel({
    required this.id,
    required this.nama,
    required this.nik,
  });

  factory BalitaModel.fromJson(Map<String, dynamic> json) {
    return BalitaModel(
      id: json['id'],
      nama: json['nama'],
      nik: json['nik'],
    );
  }
}
```

Kemudian UI dapat menggunakan:

``` dart
Text(balita.nama)
Text(balita.nik)
```

## Jadi fungsi kedua model berbeda

  -----------------------------------------------------------------------
  Model                   Berada di               Fungsi
  ----------------------- ----------------------- -----------------------
  `Balita.php`            Laravel                 Merepresentasikan dan
                                                  mengelola data di sisi
                                                  server/database

  `BalitaModel.dart`      Flutter                 Merepresentasikan data
                                                  JSON yang diterima
                                                  client
  -----------------------------------------------------------------------

Model Flutter **bukan koneksi kedua ke database**.

Model Flutter adalah representasi data pada sisi client.

------------------------------------------------------------------------

# 3. Apakah Flutter Wajib Menggunakan Model?

Secara teknis, tidak.

Aplikasi kecil masih bisa menggunakan:

``` dart
Map<String, dynamic>
```

dan mengakses:

``` dart
data['nama']
data['nik']
```

Namun untuk Prevanta, terdapat beberapa entitas seperti:

``` text
User
Balita
Pengukuran
Edukasi
Jadwal
Imunisasi
Vitamin
Verifikasi
```

Karena data cukup banyak dan digunakan di beberapa fitur, penggunaan
Model Flutter lebih mudah dipelihara daripada menyebarkan raw JSON/Map
ke banyak widget.

Jadi keputusan project:

> **Gunakan Flutter Model untuk data yang berasal dari API.**

------------------------------------------------------------------------

# 4. Struktur Final Project Flutter

Struktur yang digunakan adalah pengembangan dari struktur
`core + data + features + shared`.

``` text
lib/
│
├── main.dart
│
├── app/
│   ├── app.dart
│   └── routes/
│       └── app_routes.dart
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart
│   │   └── app_constants.dart
│   │
│   └── utils/
│       ├── validators.dart
│       └── date_formatter.dart
│
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── balita_model.dart
│   │   ├── edukasi_model.dart
│   │   ├── jadwal_model.dart
│   │   ├── pengukuran_model.dart
│   │   └── ...
│   │
│   └── services/
│       ├── api_service.dart
│       ├── auth_service.dart
│       ├── balita_service.dart
│       ├── edukasi_service.dart
│       ├── jadwal_service.dart
│       ├── pengukuran_service.dart
│       └── verifikasi_service.dart
│
├── features/
│   ├── auth/
│   │   ├── screens/
│   │   │   ├── login_screen.dart
│   │   │   └── registrasi_screen.dart
│   │   └── widgets/
│   │       └── login_form.dart
│   │
│   ├── bidan/
│   │   ├── screens/
│   │   │   ├── dashboard_screen.dart
│   │   │   └── verifikasi_screen.dart
│   │   └── widgets/
│   │
│   ├── kader/
│   │   ├── screens/
│   │   │   ├── dashboard_screen.dart
│   │   │   ├── pengukuran_screen.dart
│   │   │   ├── edukasi_screen.dart
│   │   │   └── jadwal_screen.dart
│   │   └── widgets/
│   │
│   └── orang_tua/
│       ├── screens/
│       │   ├── dashboard_screen.dart
│       │   ├── anakku_screen.dart
│       │   ├── edukasi_screen.dart
│       │   ├── profil_balita_screen.dart
│       │   └── riwayat_screen.dart
│       └── widgets/
│
└── shared/
    └── widgets/
        ├── custom_button.dart
        ├── custom_text_field.dart
        ├── loading_widget.dart
        └── error_widget.dart
```

> Tidak semua file harus dibuat sekarang. Folder/file dibuat ketika
> memang dibutuhkan oleh fitur.

------------------------------------------------------------------------

# 5. Penjelasan Setiap Folder

## 5.1 `main.dart`

`main.dart` adalah **entry point** aplikasi.

Sebaiknya jangan memasukkan seluruh konfigurasi aplikasi ke sini.

Contoh:

``` dart
void main() {
  runApp(const PrevantaApp());
}
```

Tugas utamanya:

``` text
Menjalankan aplikasi Flutter
```

------------------------------------------------------------------------

# 6. `app/`

Folder `app/` berisi konfigurasi tingkat aplikasi.

``` text
app/
├── app.dart
└── routes/
    └── app_routes.dart
```

## 6.1 `app.dart`

Berisi konfigurasi utama `MaterialApp`.

Contoh konsep:

``` dart
class PrevantaApp extends StatelessWidget {
  const PrevantaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prevanta',
      theme: AppTheme.lightTheme,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.login,
    );
  }
}
```

Tujuannya agar `main.dart` tetap sederhana.

------------------------------------------------------------------------

# 7. Routing

Flutter tetap membutuhkan mekanisme navigasi.

Contoh halaman:

``` text
LoginScreen
DashboardScreen
PengukuranScreen
ProfilScreen
```

Widget saja tidak otomatis menentukan perpindahan antarhalaman.

Routing menentukan:

``` text
"Ketika user melakukan sesuatu, aplikasi harus berpindah ke halaman mana?"
```

Contoh:

``` dart
Navigator.pushNamed(
  context,
  AppRoutes.pengukuran,
);
```

`app/routes/app_routes.dart` dapat menyimpan nama route secara terpusat.

Contoh:

``` dart
class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const pengukuran = '/pengukuran';
  static const profil = '/profil';
}
```

## Apakah folder `routes` wajib?

Tidak.

Flutter dapat menggunakan:

``` dart
Navigator.push()
```

langsung.

Namun karena Prevanta memiliki beberapa role dan halaman, routing
terpusat lebih mudah dipelihara dan lebih mudah dijelaskan saat
presentasi/pengujian.

------------------------------------------------------------------------

# 8. `core/`

`core/` berisi kebutuhan umum aplikasi yang tidak terikat pada satu
fitur tertentu.

``` text
core/
├── constants/
└── utils/
```

------------------------------------------------------------------------

# 9. `constants/`

Berisi nilai yang bersifat tetap dan digunakan di beberapa bagian
aplikasi.

Contoh:

``` text
constants/
├── api_constants.dart
└── app_constants.dart
```

## `api_constants.dart`

Contoh:

``` dart
class ApiConstants {
  static const baseUrl = 'http://alamat-server/api';

  static const login = '$baseUrl/login';
  static const balita = '$baseUrl/balita';
  static const pengukuran = '$baseUrl/pengukuran';
}
```

Dengan demikian URL tidak ditulis berulang-ulang di banyak file.

## Catatan

Jangan menjadikan constants sebagai file tempat semua hal.

Pisahkan berdasarkan kebutuhan jika project mulai besar.

------------------------------------------------------------------------

# 10. `utils/`

`utils` berisi fungsi bantuan umum yang dapat digunakan oleh beberapa
fitur.

Contoh:

``` text
utils/
├── validators.dart
└── date_formatter.dart
```

### `validators.dart`

Contoh fungsi:

``` dart
bool isValidEmail(String email) {
  // validasi email
}
```

### `date_formatter.dart`

Dapat digunakan untuk mengubah:

``` text
2026-10-02
```

menjadi format yang ditampilkan kepada pengguna.

## Jangan membuat `utils` menjadi tempat sampah

Jangan memasukkan semua logic ke:

``` text
helpers.dart
```

Misalnya:

``` text
loginUser()
getBalita()
submitPengukuran()
formatDate()
validateEmail()
```

semuanya dijadikan satu file.

Gunakan aturan:

``` text
HTTP/API        → services
Data            → models
UI              → screens/widgets
Fungsi umum     → utils
```

------------------------------------------------------------------------

# 11. `data/`

Folder `data/` menangani data yang digunakan Flutter.

``` text
data/
├── models/
└── services/
```

------------------------------------------------------------------------

# 12. `data/models/`

Berisi representasi data dari API Laravel.

Contoh:

``` text
models/
├── user_model.dart
├── balita_model.dart
├── pengukuran_model.dart
├── edukasi_model.dart
└── jadwal_model.dart
```

Model biasanya memiliki:

``` text
property
constructor
fromJson()
toJson() (jika diperlukan)
```

Contoh:

``` dart
class BalitaModel {
  final int id;
  final String nama;

  BalitaModel({
    required this.id,
    required this.nama,
  });

  factory BalitaModel.fromJson(Map<String, dynamic> json) {
    return BalitaModel(
      id: json['id'],
      nama: json['nama'],
    );
  }
}
```

------------------------------------------------------------------------

# 13. `data/services/`

Ini adalah bagian yang perlu dipahami dengan benar.

## `services` BUKAN Controller Laravel

Jangan mengatakan:

> "Service Flutter adalah Controller."

Itu misleading.

Lebih tepat:

> **Service Flutter bertanggung jawab terhadap komunikasi antara
> aplikasi Flutter dan API Laravel.**

Contoh:

``` text
data/services/
├── api_service.dart
├── auth_service.dart
├── balita_service.dart
└── pengukuran_service.dart
```

Contoh:

``` dart
class BalitaService {
  Future<List<BalitaModel>> getBalita() async {
    // HTTP GET ke Laravel API
    // menerima JSON
    // mengubah JSON menjadi BalitaModel
  }
}
```

Alurnya:

``` text
Screen
   ↓
Service
   ↓
HTTP Request
   ↓
Laravel API
   ↓
Database
```

Kemudian:

``` text
Database
   ↓
Laravel API
   ↓
JSON
   ↓
Service
   ↓
Flutter Model
   ↓
Screen
```

------------------------------------------------------------------------

# 14. Mengapa Service Dipisahkan dari Screen?

Jangan menulis seluruh request API langsung di widget:

``` dart
class PengukuranScreen extends StatelessWidget {
  // HTTP request
  // JSON parsing
  // UI
  // error handling
  // semuanya di sini
}
```

Hal tersebut membuat file UI cepat menjadi panjang dan sulit dipelihara.

Lebih baik:

``` text
PengukuranScreen
       ↓
PengukuranService
       ↓
Laravel API
```

Screen fokus pada UI.

Service fokus pada komunikasi API.

Model fokus pada representasi data.

------------------------------------------------------------------------

# 15. Mengapa Service Berdasarkan Resource, Bukan Role?

Disarankan menggunakan:

``` text
auth_service.dart
balita_service.dart
pengukuran_service.dart
edukasi_service.dart
jadwal_service.dart
```

daripada:

``` text
kader_service.dart
bidan_service.dart
orang_tua_service.dart
```

Alasannya adalah satu resource dapat digunakan oleh beberapa role.

Contoh:

``` text
                BalitaService
                  /      \
                 /        \
              Kader     Orang Tua
```

Jika seluruh service dibagi berdasarkan role, request yang sama dapat
terduplikasi.

------------------------------------------------------------------------

# 16. `features/`

`features/` mengelompokkan kode berdasarkan fitur atau bagian aplikasi.

``` text
features/
├── auth/
├── bidan/
├── kader/
└── orang_tua/
```

Ini disebut pendekatan **feature-oriented organization**.

Keuntungannya:

> Ketika mengerjakan fitur Kader, anggota kelompok dapat mencari
> sebagian besar kode Kader di satu tempat.

------------------------------------------------------------------------

# 17. `screens/`

Contoh:

``` text
features/kader/screens/
├── dashboard_screen.dart
├── pengukuran_screen.dart
└── edukasi_screen.dart
```

`Screen` adalah Widget yang merepresentasikan satu halaman aplikasi.

Contoh:

``` dart
class PengukuranScreen extends StatelessWidget {
  const PengukuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengukuran'),
      ),
      body: ...
    );
  }
}
```

------------------------------------------------------------------------

# 18. Apakah Screen Berbeda dengan Widget?

Secara teknis:

> **Tidak. Screen juga merupakan Widget.**

Flutter memang dibangun dari widget yang dapat bersarang.

Contoh:

``` text
PengukuranScreen
│
├── Scaffold
│   ├── AppBar
│   └── Body
│       ├── Column
│       │   ├── Text
│       │   ├── TextField
│       │   └── Button
│       │
│       └── PengukuranCard
```

Semua pada akhirnya adalah Widget.

Istilah `Screen` hanya digunakan sebagai **konvensi** untuk membedakan:

``` text
Screen/Page
→ satu halaman aplikasi

Widget
→ komponen UI yang dapat digunakan di dalam halaman
```

------------------------------------------------------------------------

# 19. `features/.../widgets/`

Widget yang hanya berkaitan dengan satu fitur dapat ditempatkan di dalam
fitur tersebut.

Contoh:

``` text
features/kader/widgets/
├── pengukuran_form.dart
└── pengukuran_card.dart
```

Jika widget hanya digunakan Kader, tidak perlu memasukkannya ke
`shared`.

------------------------------------------------------------------------

# 20. `shared/widgets/`

Berisi widget yang digunakan oleh banyak fitur.

Contoh:

``` text
shared/widgets/
├── custom_button.dart
├── custom_text_field.dart
├── loading_widget.dart
└── error_widget.dart
```

Contoh:

``` text
CustomButton
   ↑
   ├── Login
   ├── Register
   ├── Kader
   └── Orang Tua
```

Jika widget hanya digunakan satu fitur, letakkan di:

``` text
features/<fitur>/widgets/
```

------------------------------------------------------------------------

# 21. Perbedaan `features/widgets` dan `shared/widgets`

Gunakan aturan sederhana:

``` text
Hanya dipakai satu fitur?
        ↓
features/<fitur>/widgets/

Dipakai banyak fitur?
        ↓
shared/widgets/
```

Jangan langsung memasukkan semua widget ke `shared`.

------------------------------------------------------------------------

# 22. Apakah Kita Perlu Controller Flutter?

Untuk struktur awal:

> **Tidak perlu membuat folder `controllers/` hanya karena MVC
> dipelajari di mata kuliah.**

Flutter tidak harus dipaksa menjadi MVC Laravel.

Kita menggunakan konsep yang sesuai dengan kebutuhan Flutter.

Awalnya:

``` text
Screen
   ↓
Service
   ↓
API
```

Jika sebuah screen mulai memiliki state/logic yang sangat kompleks,
barulah dapat dipertimbangkan controller atau state-management tertentu.

Contohnya:

``` text
features/
└── kader/
    ├── controllers/
    │   └── pengukuran_controller.dart
    ├── screens/
    │   └── pengukuran_screen.dart
    └── widgets/
```

Tetapi jangan membuatnya sebelum diperlukan.

> **Struktur mengikuti kompleksitas aplikasi, bukan membuat kompleksitas
> hanya agar terlihat profesional.**

------------------------------------------------------------------------

# 23. Hubungan Struktur Flutter dengan Struktur Laravel

Jangan mencari pasangan folder yang harus identik.

Contoh:

``` text
LARAVEL                         FLUTTER

app/Models/                     data/models/
Balita.php                      balita_model.dart

app/Http/Controllers/           data/services/
AuthController.php              auth_service.dart

resources/views/                features/.../screens/

resources/views/.../partials/   features/.../widgets/
                                atau shared/widgets/

routes/web.php                  app/routes/app_routes.dart
```

Tetapi hubungan tersebut hanya **analogi fungsi**, bukan berarti
keduanya adalah komponen yang sama.

Khusus:

``` text
Laravel Controller
≠
Flutter Service
```

dan:

``` text
Laravel Model
≠
Flutter Model
```

------------------------------------------------------------------------

# 24. Perbandingan MVC Laravel dengan Flutter

Laravel:

``` text
Request
   ↓
Route
   ↓
Controller
   ↓
Model
   ↓
Database
   ↓
Response
```

Flutter:

``` text
User
   ↓
Screen / Widget
   ↓
Service
   ↓
HTTP
   ↓
Laravel API
```

Data kembali:

``` text
Laravel API
   ↓
JSON
   ↓
Service
   ↓
Model
   ↓
Screen / Widget
```

Jadi **Flutter bukan salinan MVC Laravel**.

------------------------------------------------------------------------

# 25. Contoh Alur Login

Misalnya user login.

``` text
LoginScreen
    │
    │ email + password
    ↓
AuthService
    │
    │ POST /api/login
    ↓
Laravel API
    │
    ↓
AuthController
    │
    ↓
User Model
    │
    ↓
MySQL
```

Response:

``` text
MySQL
 ↓
Laravel
 ↓
JSON
 ↓
AuthService
 ↓
UserModel
 ↓
Login/App
```

Contoh JSON:

``` json
{
  "user": {
    "id": 1,
    "nama": "Ahmad",
    "role": "orang_tua"
  },
  "token": "..."
}
```

Flutter dapat mengubah bagian user menjadi:

``` dart
UserModel
```

Kemudian aplikasi dapat menentukan halaman berdasarkan role.

------------------------------------------------------------------------

# 26. Contoh Alur Data Balita

Misalnya Orang Tua membuka halaman anak.

``` text
AnakkuScreen
      ↓
BalitaService
      ↓
GET /api/balita
      ↓
Laravel API
      ↓
Balita Model Laravel
      ↓
MySQL
```

Response:

``` json
[
  {
    "id": 1,
    "nama": "Budi",
    "nik": "3509..."
  }
]
```

Flutter:

``` text
JSON
 ↓
BalitaModel.fromJson()
 ↓
List<BalitaModel>
 ↓
AnakkuScreen
 ↓
BalitaCard
```

------------------------------------------------------------------------

# 27. Aturan Penempatan File

Gunakan checklist ini ketika membuat file baru.

### Apakah ini halaman UI?

``` text
→ features/.../screens/
```

### Apakah ini komponen UI yang hanya dipakai satu fitur?

``` text
→ features/.../widgets/
```

### Apakah ini komponen UI yang dipakai banyak fitur?

``` text
→ shared/widgets/
```

### Apakah ini representasi data API?

``` text
→ data/models/
```

### Apakah ini melakukan HTTP/API request?

``` text
→ data/services/
```

### Apakah ini konstanta umum?

``` text
→ core/constants/
```

### Apakah ini fungsi bantuan umum?

``` text
→ core/utils/
```

### Apakah ini konfigurasi aplikasi?

``` text
→ app/
```

### Apakah ini route/navigasi terpusat?

``` text
→ app/routes/
```

### Apakah ini entry point?

``` text
→ main.dart
```

------------------------------------------------------------------------

# 28. Prinsip Pengembangan Kelompok

Agar struktur tetap konsisten, seluruh anggota kelompok sebaiknya
mengikuti aturan berikut.

## 1. Jangan membuat folder baru tanpa alasan

Jangan membuat:

``` text
repositories/
controllers/
providers/
managers/
helpers/
handlers/
```

hanya karena terlihat profesional.

Buat ketika memang ada kebutuhan.

------------------------------------------------------------------------

## 2. Jangan menaruh semua logic di Screen

Hindari:

``` text
Screen
├── UI
├── HTTP
├── parsing JSON
├── validasi
├── database logic
└── semua logic lainnya
```

Pisahkan sesuai tanggung jawab.

------------------------------------------------------------------------

## 3. Jangan mengakses database langsung dari Flutter

Flutter:

``` text
Flutter → Laravel API → MySQL
```

Bukan:

``` text
Flutter → MySQL
```

------------------------------------------------------------------------

## 4. Jangan menyamakan Service dengan Controller

Gunakan istilah:

> `Service = komunikasi dengan API`

bukan:

> `Service = Controller Laravel`

------------------------------------------------------------------------

## 5. Jangan menyamakan Model Flutter dengan Model Laravel

Keduanya mempunyai konteks berbeda:

``` text
Laravel Model
→ server/database

Flutter Model
→ client/API response
```

------------------------------------------------------------------------

# 29. Kenapa Struktur Ini Cocok untuk Project Mahasiswa?

Struktur ini sengaja tidak menggunakan arsitektur enterprise yang
terlalu kompleks.

Kita belum membutuhkan:

``` text
Domain Layer
Repository Pattern
Use Case Layer
Dependency Injection Container
Data Source Abstraction
Multiple State Management Layers
```

kecuali memang project berkembang sampai membutuhkan hal tersebut.

Untuk project mahasiswa, targetnya:

``` text
Rapi
+
Konsisten
+
Mudah dipahami
+
Mudah dikembangkan
+
Mudah dijelaskan saat presentasi
```

bukan:

``` text
Sebanyak mungkin folder
```

------------------------------------------------------------------------

# 30. Gambaran Akhir

Secara sederhana, struktur project kita dapat dipahami seperti ini:

``` text
lib/
│
├── main.dart
│       ↓
│   Menjalankan aplikasi
│
├── app/
│   ├── app.dart
│   │      ↓
│   │   konfigurasi aplikasi
│   │
│   └── routes/
│          ↓
│       navigasi
│
├── core/
│   ├── constants/
│   │      ↓
│   │   nilai umum/konstan
│   │
│   └── utils/
│          ↓
│       fungsi bantuan
│
├── data/
│   ├── models/
│   │      ↓
│   │   bentuk data API
│   │
│   └── services/
│          ↓
│       komunikasi API
│
├── features/
│   ├── auth/
│   ├── bidan/
│   ├── kader/
│   └── orang_tua/
│       ↓
│     halaman & komponen berdasarkan fitur
│
└── shared/
       ↓
    widget umum yang dipakai banyak fitur
```

------------------------------------------------------------------------

# 31. Kesimpulan

Struktur final yang dipilih kelompok adalah:

``` text
core
data
features
shared
app
main.dart
```

Dengan pembagian tanggung jawab:

``` text
main.dart
→ entry point

app/
→ konfigurasi aplikasi dan routing

core/
→ kebutuhan umum aplikasi

data/models/
→ representasi data dari API

data/services/
→ komunikasi Flutter dengan API Laravel

features/
→ fitur aplikasi beserta screen dan widget khususnya

shared/widgets/
→ widget umum yang digunakan banyak fitur
```

Dan tiga konsep yang paling penting untuk tidak salah dipahami:

``` text
Flutter Service
≠ Laravel Controller

Flutter Model
≠ Laravel Model

Screen
= Widget yang digunakan sebagai halaman aplikasi
```

Arsitektur komunikasi:

``` text
             FLUTTER
                │
        ┌───────┴────────┐
        │                │
     Screen           Service
        │                │
        │                ↓
        │             HTTP/API
        │                │
        │                ↓
        │             LARAVEL
        │                │
        │           Controller
        │                │
        │              Model
        │                │
        │                ↓
        │             MySQL
        │
        ←── JSON ────────┘
                │
             Model
                │
             Widget
```

> **Prinsip utama project:** buat struktur yang cukup rapi untuk
> memisahkan tanggung jawab, tetapi jangan menambahkan lapisan
> arsitektur yang belum dibutuhkan.

Dokumen ini menjadi **konvensi struktur Flutter Prevanta**. Jika anggota
kelompok ingin menambahkan folder atau pola baru, pastikan ada kebutuhan
teknis yang jelas dan struktur tersebut disepakati bersama sebelum
diterapkan.
