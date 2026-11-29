# Spesifikasi Tugas Mobile: BlogPost

**Status dokumen:** Acuan checklist implementasi minimum tugas
**Status implementasi:** Parsial; ada model dan scaffold integrasi API, tetapi alur BlogPost end-to-end belum selesai
**Ruang lingkup:** Checklist tugas untuk model JSON/code generation, GET dan POST BlogPost, layar daftar dan detail, formulir create terautentikasi, CI/CD, README, dan publikasi perubahan. Edit, hapus, dan star bukan bagian dari tugas minimum ini.

> Dokumen ini adalah spesifikasi target, bukan laporan bahwa semua butir sudah selesai. Checklist hanya boleh dicentang setelah implementasi atau verifikasinya benar-benar dilakukan.

## 1. Tujuan dan batas fitur

Aplikasi mobile menyediakan alur BlogPost yang mengambil daftar tulisan dari backend Django REST Framework (DRF), menampilkan detail tulisan, dan memungkinkan pengguna yang terautentikasi serta memiliki izin membuat BlogPost baru.

Tugas ini memakai endpoint `/api/v1/blog-posts/` dan menggantikan fitur Pengalaman di aplikasi mobile dengan alur BlogPost. Fitur Project yang sudah ada tetap dipertahankan.

Batas minimum tugas:

- model BlogPost dan serialisasi JSON;
- membaca daftar BlogPost melalui GET;
- menampilkan daftar dengan loading, error/retry, empty, dan refresh;
- menampilkan detail entri yang dipilih;
- membuka daftar dari kartu halaman utama dan `LeftDrawer`;
- melindungi form dan pengiriman POST dengan `ensureLoggedIn(context)` serta token di `AuthState`;
- menangani error API termasuk status `401`;
- memenuhi checklist CI/CD dan README pada bagian berikut.

Operasi edit, hapus, dan star, serta perubahan kontrak/backend selain dukungan TokenAuthentication yang sudah tersedia, berada di luar ruang lingkup tugas minimum ini.

## 2. Kontrak BlogPost DRF

### 2.1 Field response

```json
{
  "id": 1,
  "title": "Judul tulisan",
  "content": "Isi tulisan",
  "category": "web-development",
  "picture_link": "https://example.com/blog.png",
  "created_at": "2026-11-27T12:00:00Z",
  "star_count": 0,
  "is_starred": false
}
```

| Field | Tipe Dart yang disarankan | Aturan |
|---|---|---|
| `id` | `int?` | ID integer ditetapkan server; jangan kirim saat POST. |
| `title` | `String` | Wajib; backend membuang tag HTML, memangkas spasi, dan menolak nilai kosong. Maksimum 255 karakter dari model backend. |
| `content` | `String` | Wajib; backend membuang tag HTML, memangkas spasi, dan menolak nilai kosong. Tidak ada batas maksimum tambahan dari backend yang perlu dibuat-buat di client. |
| `category` | `String` | Pilihan `ai`, `dsa`, `web-development`, `career`, `personal`; default `ai`. |
| `picture_link` | `String?` | Opsional/null; jika diberikan harus URL valid. Ini URL gambar, bukan file upload. |
| `created_at` | `DateTime?` | Ditetapkan server; tidak dikirim saat POST. |
| `star_count` | `int` | Dihitung server; default pembacaan `0`; bukan input POST. |
| `is_starred` | `bool` | Dihitung server; default pembacaan `false`; bukan input POST. |

Aplikasi menampilkan `title` dan `content` sebagai teks, bukan HTML. Response BlogPost tidak memuat identitas pemberi star; daftar dan detail tugas ini tidak menampilkan identitas tersebut.

### 2.2 Endpoint dan autentikasi

Semua path berada di bawah `<API_BASE_URL>/api/v1/`. `API_BASE_URL` adalah origin/base backend tanpa suffix `/api/v1`.

| Kegunaan | Method/path | Kontrak |
|---|---|---|
| Daftar | `GET /blog-posts/` | Publik; mengembalikan array JSON langsung, bukan objek `results`; urutan backend `title`, lalu `id`; tidak dipaginasi. |
| Detail | `GET /blog-posts/<id>/` | Publik; `id` integer; mengembalikan satu objek BlogPost. |
| Buat | `POST /blog-posts/` | Request JSON berisi `title`, `content`, `category`, `picture_link` (opsional). Berhasil dengan `201 Created` dan objek hasil server. Memerlukan token valid dan izin create superuser. |

Backend saat ini menempatkan `TokenAuthentication` pada konfigurasi autentikasi global dan view BlogPost tidak menggantinya dengan kelas autentikasi session-only. Karena itu, request POST mobile harus benar-benar menyertakan:

```http
Authorization: Token <key>
Content-Type: application/json
Accept: application/json
```

Mendapatkan token berarti pengguna terautentikasi, tetapi tidak otomatis berarti pengguna berhak membuat post: permission backend membatasi `POST` koleksi kepada superuser. Untuk pengguna yang terautentikasi tetapi tidak berhak, tangani `403 Forbidden` sebagai penolakan izin dan jangan menghapus token.

Contoh body create:

```json
{
  "title": "Judul tulisan",
  "content": "Isi tulisan",
  "category": "web-development",
  "picture_link": "https://example.com/blog.png"
}
```

Jangan sertakan `id`, `created_at`, `star_count`, atau `is_starred` pada body create. Bila URL gambar tidak diisi, field dapat dihilangkan atau dikirim null/string kosong sesuai representasi model dan validasi serializer.

## 3. Model JSON dan code generation

### 3.1 Persyaratan model

Buat atau lengkapi `lib/models/blog_post.dart` sebagai model yang cocok dengan `BlogPostSerializer` DRF:

- gunakan `@JsonSerializable(fieldRename: FieldRename.snake)`;
- gunakan `part 'blog_post.g.dart';` dan factory `fromJson` serta `toJson` yang dihasilkan;
- gunakan `@JsonKey(includeToJson: false)` untuk `id` yang ditetapkan server;
- jangan serialize field server-only (`createdAt`, `starCount`, `isStarred`) ke body create;
- berikan nilai default yang sesuai untuk field response opsional/defaultable: `category` = `ai`, `starCount` = `0`, `isStarred` = `false`; representasikan `pictureLink` dan `createdAt` sebagai nullable bila tidak ada;
- pertahankan tipe ID sebagai integer, timestamp sebagai `DateTime?`, dan kategori sesuai enum backend.

Saat ini `lib/models/blog_post.dart` sudah ada dengan anotasi, field dasar, nilai default, dan pengecualian serialization pada field server-owned. Periksa kesesuaiannya dengan kontrak di atas; jangan menganggapnya lolos tanpa menjalankan generator dan memverifikasi hasilnya.

### 3.2 File generated

Jalankan dari root aplikasi:

```sh
dart run build_runner build --delete-conflicting-outputs
```

Berkas `lib/models/blog_post.g.dart` harus terbentuk dan dapat digunakan oleh aplikasi. Berkas `*.g.dart`:

- tetap dikecualikan dari Git melalui `.gitignore`;
- dikecualikan dari static analysis melalui `analyzer.exclude` pada `analysis_options.yaml`.

`.gitignore` saat ini sudah mencakup `*.g.dart`. `analysis_options.yaml` yang diperiksa belum mengecualikan file tersebut; tambahkan pola yang sesuai, misalnya `**/*.g.dart`, tanpa mengecualikan source model.

## 4. Integrasi `ApiClient` (GET dan POST)

Perluas `lib/services/api_client.dart` dengan metode publik bertipe untuk BlogPost:

- GET daftar `GET /api/v1/blog-posts/`, mem-parsing array JSON menjadi `List<BlogPost>`;
- GET detail `GET /api/v1/blog-posts/<id>/`, mem-parsing objek menjadi `BlogPost`;
- POST `POST /api/v1/blog-posts/`, menerima model atau field writable dan mengembalikan BlogPost dari response `201`.

Untuk POST:

- baca token dari `AuthState`/pemanggil dan kirim `Authorization: Token <key>`;
- kirim `Accept: application/json`, `Content-Type: application/json`, dan JSON dengan field writable saja;
- gunakan `ApiException` untuk response non-2xx sesuai pola client yang ada;
- jangan mengasumsikan token yang hanya tersedia di `AuthState` otomatis ditambahkan oleh header helper. Tambahkan token secara eksplisit pada request BlogPost;
- tes request dengan HTTP client tiruan agar method, path, header, body, status handling, dan parsing dapat diverifikasi.

Client saat ini sudah memiliki metode GET list/detail dan create BlogPost. Namun `createBlogPost()` masih menggunakan `_projectHeaders(write: true)`, yaitu helper session/CSRF yang tidak membaca token `AuthState`; perilaku itu belum memenuhi target POST Token di atas dan harus direfaktor untuk tugas ini.

## 5. Layar daftar BlogPost

Buat layar daftar di `lib/screens/` dan hubungkan ke GET BlogPost.

- Inisialisasi `Future<List<BlogPost>>` di dalam `initState()`; jangan membuat Future baru pada setiap pemanggilan `build()`.
- Gunakan `FutureBuilder` untuk memetakan status Future.
- Bungkus daftar dengan `RefreshIndicator`; aksi refresh meminta ulang daftar dan menampilkan hasil/error terbaru.
- Tampilkan keadaan loading yang jelas.
- Jika request gagal, tampilkan pesan error yang dapat dipahami dan tombol **Retry** yang memulai request baru.
- Jika response berupa array kosong, tampilkan empty state yang jelas.
- Jika ada item, tampilkan informasi yang cukup untuk mengenalinya, sekurang-kurangnya judul dan kategori; gambar opsional dan tanggal dapat ditampilkan jika tersedia.
- Ketukan pada item membuka layar detail khusus untuk item itu.
- GET daftar bersifat publik; jangan meminta login untuk membaca.

Endpoint mengembalikan array langsung tanpa pagination dan diurutkan berdasarkan judul lalu ID. Jangan mengasumsikan bentuk `{ "results": [...] }` atau urutan kronologis terbaru.

## 6. Layar detail

Buat layar detail BlogPost khusus di `lib/screens/` yang dibuka saat item daftar diketuk. Layar menampilkan seluruh field entri yang tersedia dan relevan:

- judul;
- isi lengkap;
- kategori;
- URL gambar bila ada, dengan fallback jika kosong/gagal dimuat;
- waktu pembuatan jika ada;
- jumlah/status star sebagai data response read-only, tanpa aksi toggle dalam scope minimum ini.

Tombol kembali kembali ke daftar. Detail dapat menerima model yang dipilih dari daftar dan/atau memuat ulang melalui GET detail; kedua cara harus menangani error dengan baik.

## 7. Navigasi ke daftar

Hubungkan **List Screen** BlogPost:

- ke kartu aksi yang menggantikan fitur Pengalaman pada halaman utama;
- ke opsi BlogPost/Blog pada `LeftDrawer`.

Kedua entry point membuka daftar, bukan langsung membuka form create. Pertahankan navigasi Home dan Tambah Proyek. Hindari menumpuk salinan daftar yang tidak perlu bila entry point dipilih saat daftar sudah terbuka.

## 8. Form create dengan autentikasi

Refactor `lib/screens/blog_post_form.dart` agar menyimpan post melalui API, bukan hanya menampilkan dialog ringkasan lokal.

### 8.1 Login dan akses form

- Saat form dibuka dari entry point create, panggil `ensureLoggedIn(context)`; bila login dibatalkan/tidak berhasil, jangan membuka form.
- Saat tombol **Simpan** ditekan, validasi form terlebih dahulu, kemudian panggil kembali `ensureLoggedIn(context)` sebelum request agar token masih tersedia.
- Ambil token terkini dari `AuthState` dan teruskan ke metode POST; jangan membaca/menyimpan salinan token lama yang bisa kedaluwarsa.
- Login guard memastikan ada token tersimpan, tetapi permission backend tetap otoritatif: POST create memerlukan akun superuser.

### 8.2 Input dan validasi

| Field | Wajib | Aturan |
|---|---:|---|
| Judul | Ya | Trim; tidak kosong; maksimum 255 karakter. |
| Isi | Ya | Trim; tidak kosong; jangan menambahkan batas karakter yang tidak ditetapkan backend. |
| Kategori | Ya | Salah satu kategori backend: `ai`, `dsa`, `web-development`, `career`, `personal`; default `ai`. |
| URL gambar | Tidak | Kosong/null diperbolehkan; bila diisi harus URL valid. Tidak ada upload file. |

Saat Save ditekan, jalankan validasi form terlebih dahulu. Input tidak valid harus menampilkan pesan pada field terkait dan tidak mengirim request.

### 8.3 Pengiriman dan penanganan hasil

- Tampilkan loading/nonaktifkan Save saat POST berlangsung untuk mencegah pengiriman ganda.
- Pada sukses `201`, gunakan objek response server, tampilkan konfirmasi, lalu izinkan kembali ke daftar atau minta daftar dimuat ulang agar post baru langsung terlihat.
- Tangani `ApiException` dengan SnackBar/pesan yang sesuai.
- Pada `401 Unauthorized`, hapus token/sesi lokal melalui `AuthState.logout()` (termasuk bila logout server gagal) lalu minta login kembali melalui `ensureLoggedIn(context)` jika halaman masih aktif.
- Pada `403 Forbidden`, jelaskan bahwa pengguna terautentikasi tetapi tidak memiliki izin membuat post; jangan menghapus token atau menyatakan login gagal.
- Pada validasi `400` atau gangguan jaringan/server lain, tampilkan error, pertahankan input agar dapat diperbaiki/dikirim ulang, dan jangan tampilkan konfirmasi sukses.
- Pastikan cek `mounted` dilakukan setelah operasi async sebelum memakai `BuildContext` atau memperbarui UI.

Form saat ini telah menyediakan input dan validasi awal tetapi tombol Save hanya menampilkan dialog ringkasan. Form belum mengirim POST atau mensyaratkan `ensureLoggedIn`; ini adalah gap yang harus ditutup.

## 9. CI/CD

Workflow `.github/workflows/main.yaml` harus menggunakan `VeryGoodOpenSource/very_good_workflows` untuk job Flutter dan membangun APK Android release. Build artifact harus diunggah dengan nama tepat `app-release-apk` dan mengandung `app-release.apk` yang dapat diunduh dari workflow run GitHub Actions.

Checklist verifikasi:

- workflow berjalan sukses pada GitHub untuk commit/branch yang relevan;
- job reusable `very_good_workflows` sukses;
- job build APK release sukses;
- artifact `app-release-apk` muncul dan dapat diunduh;
- bila CI menggunakan `API_BASE_URL`, secret/variable production disetel dengan aman dan tidak dicantumkan sebagai kredensial di source.

Workflow saat ini sudah merujuk reusable workflow `very_good_workflows`, menjalankan build_runner, membangun release APK, dan mengunggah artifact bernama `app-release-apk`. Keberadaan konfigurasi tersebut bukan bukti bahwa workflow terbaru sudah berhasil; verifikasi keberhasilan dan unduhan harus dilakukan pada GitHub.

## 10. README, disclosure, dan repositori

Perbarui `README.md` untuk tugas ini.

### 10.1 Badge dan setup

- Letakkan badge status workflow CI GitHub Actions di bagian atas README, tertaut ke workflow pada repositori mobile publik.
- Berikan langkah setup yang dapat diikuti: instal dependency dengan `flutter pub get`, jalankan code generation dengan perintah pada bagian 3, lalu cara menjalankan/build aplikasi.
- Jelaskan cara mengatur `--dart-define=API_BASE_URL=<URL_API>`; nilai harus berupa base URL backend tanpa `/api/v1` di akhir karena client menambahkan path API.
- Sertakan tautan repository backend Django: `https://github.com/victorimans/myportofolio`.
- Sertakan URL API yang sudah dideploy agar asisten dosen dapat menguji integrasi end-to-end. URL tersebut belum ditemukan dalam dokumentasi yang diperiksa; gunakan placeholder `<URL API production>` sampai alamat yang benar diberikan. Jangan mengarang alamat atau menyamakan URL repository dengan URL API.

Contoh bentuk perintah (ganti placeholder dengan URL lingkungan yang benar):

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=<URL_API>
```

### 10.2 Refleksi dan AI disclosure

- README harus memuat jawaban untuk semua pertanyaan reflektif yang diminta instruksi resmi tugas.
- Prompt pertanyaan reflektif belum disertakan pada bahan spesifikasi ini. Tambahkan placeholder dan lengkapi setelah pertanyaan resmi tersedia; jangan mengarang prompt atau jawaban.
- Tambahkan AI disclosure yang akurat tentang bantuan AI pada model/API/UI/dokumentasi yang benar-benar digunakan. Mahasiswa meninjau dan bertanggung jawab atas jawaban serta kode final.

README saat ini sudah memiliki jawaban dan AI disclosure untuk Tugas 7 dan Tugas 8, tetapi belum memiliki setup khusus BlogPost, badge CI, link deployment API, atau prompt refleksi untuk tugas ini. Jangan menghapus materi tugas sebelumnya yang masih diperlukan.

### 10.3 Commit dan publikasi

Commit dan push hasil tugas ke repository GitHub publik yang sama dengan Assignment 8. Remote mobile yang ditemukan adalah `https://github.com/victorimans/myportofolio_mobile`; pastikan repository dan branch tujuan sesuai instruksi kuliah sebelum publikasi. Commit/push adalah langkah yang dilakukan pemilik repository, bukan bagian yang diklaim selesai oleh dokumen ini.

## 11. Baseline implementasi yang diperiksa

Baseline ini mencatat keadaan source yang ditemukan saat spesifikasi diperbarui; status runtime/CI tidak diuji melalui pemeriksaan source saja.

| Area | Baseline yang ditemukan | Pekerjaan tersisa untuk scope tugas |
|---|---|---|
| Model | `lib/models/blog_post.dart` sudah memakai `JsonSerializable`, field snake_case, ID dan field server-only read-only, serta default kategori/star. | Verifikasi anotasi/default/type terhadap serializer; jalankan generator dan pastikan hasil konsisten. |
| Generated code | `blog_post.g.dart` tersedia; `.gitignore` mengabaikan `*.g.dart`. | Jalankan ulang build_runner; tambahkan pengecualian `*.g.dart` ke `analysis_options.yaml` dan verifikasi analyzer. |
| API GET/POST | `ApiClient` memiliki GET list/detail dan create scaffolding. | POST saat ini menggunakan session helper, bukan header token `AuthState`; ubah sesuai kontrak TokenAuthentication backend dan uji request. |
| List/detail | Belum ditemukan screen daftar/detail BlogPost yang memenuhi kebutuhan tugas. | Buat kedua screen dan navigasinya. |
| Form | `BlogPostFormPage` berisi input/validasi dasar dan dialog ringkasan. | Panggil login guard saat buka/submit, POST memakai token, serta tangani success/error. |
| Auth state | `AuthState` menyimpan token dan memiliki `logout()`; `ensureLoggedIn` menguji status login/token. | Gunakan token terbaru saat POST; implementasikan penanganan `401` serta login ulang. |
| CI | Workflow sudah memuat reusable workflow, build APK release, dan upload artifact dengan nama yang diminta. | Periksa workflow run di GitHub dan unduh artifact untuk membuktikan sukses. |
| README | Berisi materi Tugas 7/8 dan disclosure sebelumnya. | Tambahkan badge, setup/codegen/API URL, refleksi tugas ini, dan disclosure yang relevan. |

## 12. Checklist penerimaan minimum

### Model dan code generation

- [x] Model BlogPost cocok dengan field dan tipe serializer DRF serta memakai `@JsonSerializable(fieldRename: FieldRename.snake)`.
- [x] ID yang dibuat server menggunakan `@JsonKey(includeToJson: false)`; field server-only tidak ikut body POST.
- [x] Field opsional/default memiliki nilai dan nullability yang sesuai kontrak backend.
- [x] `dart run build_runner build --delete-conflicting-outputs` berjalan sukses dan hasil `.g.dart` sesuai model.
- [x] `*.g.dart` diabaikan oleh `.gitignore` dan `analysis_options.yaml`.

### GET, daftar, detail, dan navigasi

- [x] ApiClient GET list mem-parsing array JSON langsung; GET detail mem-parsing satu BlogPost.
- [x] List Screen memakai `FutureBuilder` dengan Future yang dibuat di `initState()`, serta `RefreshIndicator`.
- [x] List Screen menangani loading, error dengan tombol Retry, empty, dan daftar berisi.
- [x] Tap item membuka Detail Screen yang menampilkan seluruh field entri yang tersedia.
- [x] Kartu halaman utama dan `LeftDrawer` membuka List Screen, bukan form; fitur Project yang sudah ada tetap berfungsi.

### Form dan POST terautentikasi

- [ ] Form meminta autentikasi melalui `ensureLoggedIn(context)` ketika dibuka dan sebelum submit.
- [ ] Validasi input mencegah POST bila data tidak valid.
- [ ] POST memakai `/api/v1/blog-posts/`, JSON writable fields, dan `Authorization: Token <key>` dari token terkini di `AuthState`.
- [ ] Akun tanpa izin create menerima pesan `403` yang jelas tanpa kehilangan token.
- [ ] `ApiException` ditangani dengan SnackBar/error yang sesuai; `401` membersihkan sesi/token lokal dan meminta login kembali.
- [ ] Sukses menampilkan konfirmasi dan memungkinkan kembali ke daftar atau refresh sehingga post baru terlihat.
- [ ] Request failure mempertahankan input dan tidak menampilkan konfirmasi sukses.

### CI/CD, dokumentasi, dan rilis

- [ ] Workflow GitHub Actions sukses pada GitHub dan menggunakan `very_good_workflows`.
- [ ] Workflow menghasilkan artifact `app-release-apk` berisi APK release yang dapat diunduh; verifikasi dilakukan di halaman run GitHub.
- [ ] README memiliki badge CI di bagian atas dan instruksi setup, build_runner, serta `--dart-define=API_BASE_URL`.
- [ ] README menautkan repository backend Django dan mencantumkan URL API production yang benar (placeholder harus diganti sebelum tugas dinyatakan lengkap).
- [ ] README menjawab semua prompt reflektif resmi setelah prompt tersedia.
- [ ] README memuat AI disclosure yang akurat untuk pekerjaan ini dan materi Assignment 8 yang masih relevan tetap dipertahankan.
- [ ] Perubahan di-commit dan di-push ke repository GitHub publik yang sama dengan Assignment 8.

### Kualitas

- [ ] Tambahkan/selaraskan test untuk model JSON, ApiClient GET/POST (termasuk header token), list/detail, auth/error form, serta navigasi Blog.
- [ ] Jalankan `flutter analyze` dan test yang relevan; catat atau klaim hasil hanya setelah perintah benar-benar berhasil.
