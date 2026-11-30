[![CI](https://github.com/victorimans/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/victorimans/myportofolio_mobile/actions/workflows/main.yaml)

Nama : Victoriano Iman Santosa
NPM : 2506544353
Kelas : PBP B

## Setup dan integrasi API

### Prasyarat

Pastikan Flutter SDK dan Dart tersedia, lalu jalankan perintah berikut dari root repository:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Jalankan aplikasi atau buat APK release dengan base URL backend yang dapat diakses dari perangkat. Ganti `<URL_API>` dengan URL origin backend tanpa suffix `/api/v1`; aplikasi menambahkan path tersebut sendiri:

```sh
flutter run --dart-define=API_BASE_URL=https://victoriano-iman-myportofolio.pws.cs.ui.ac.id
flutter build apk --release --dart-define=API_BASE_URL=https://victoriano-iman-myportofolio.pws.cs.ui.ac.id
```

Untuk Android Emulator, backend lokal di komputer host umumnya dapat dijangkau melalui `http://10.0.2.2:8000`. Untuk perangkat fisik atau pengujian production, gunakan URL backend yang benar dan dapat dijangkau perangkat.

- Repository backend Django: [victorimans/myportofolio](https://github.com/victorimans/myportofolio)
- URL API production untuk verifikasi end-to-end: [https://victoriano-iman-myportofolio.pws.cs.ui.ac.id/](https://victoriano-iman-myportofolio.pws.cs.ui.ac.id/). Gunakan URL base ini untuk `API_BASE_URL` (tanpa suffix `/api/v1`); aplikasi menambahkan path endpoint sendiri. URL repository backend di atas bukan URL API.

## AI disclosure Tugas 7

AI digunakan untuk membantu menyusun dan merapikan penjelasan jawaban. Daftar widget dan contoh penggunaannya disesuaikan dengan kode proyek pada `lib/main.dart` dan `lib/menu.dart`, lalu perlu ditinjau kembali oleh mahasiswa.

- [Sesi Menjawab Pertanyaan Tugas 7](<docs\AI Disclosure\Tugas 7\session-34e868b5-09bb-4a09-9c1d-734f1500ed4a.md>)

## Tugas 7
### Soal : 
1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

3. Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

4. Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?

5. Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?

6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

### Jawaban :

1. Widget tree adalah susunan widget yang membentuk antarmuka aplikasi Flutter. Setiap widget dapat menjadi induk (parent) bagi satu atau beberapa widget anak (child). Induk menentukan bagaimana anak disusun, diberi batasan ukuran, atau diberi gaya; anak mengisi bagian antarmuka yang ditentukan induknya. Contohnya, pada halaman ini `Scaffold` menjadi induk untuk `AppBar` dan `body`, lalu `Padding` membungkus `Column`, dan `Column` berisi widget-widget seperti `Row`, `Center`, dan `Text`. Struktur ini disusun secara deklaratif di dalam metode `build`.

2. Berikut widget yang digunakan di `lib/main.dart` dan `lib/menu.dart`:

- `MyApp`: widget kustom sekaligus titik awal pohon antarmuka; mengembalikan `MaterialApp`.
- `MaterialApp`: menyediakan konfigurasi dasar aplikasi Material, seperti tema dan halaman awal.
- `MyHomePage`: widget kustom yang menyusun halaman utama portofolio.
- `Scaffold`: kerangka halaman, termasuk area app bar dan body.
- `AppBar`: menampilkan bilah atas dengan judul `MyPortfolio`.
- `Text`: menampilkan judul, sambutan, informasi profil, dan pesan pada snackbar.
- `Padding`: memberi jarak di sekeliling konten atau anaknya.
- `Column`: menyusun anak-anak secara vertikal.
- `Row`: menyusun kartu informasi secara horizontal.
- `InfoCard`: widget kustom untuk menampilkan judul dan isi informasi (NPM, nama, dan kelas) dalam kartu.
- `SizedBox`: memberi jarak kosong dengan ukuran tertentu.
- `Center`: menempatkan konten anak di tengah.
- `GridView.count`: menyusun daftar item menu ke dalam kisi dengan jumlah kolom tertentu.
- `ItemCard`: widget kustom yang menampilkan satu item menu sebagai kartu yang dapat ditekan.
- `Card`: memberi tampilan kartu pada informasi profil.
- `Container`: menjadi wadah untuk mengatur ukuran, padding, dan tata letak konten.
- `Material`: menyediakan permukaan Material berwarna dan sudut membulat bagi kartu menu.
- `InkWell`: membuat kartu menu merespons ketukan dan menjalankan aksi `onTap`.
- `Icon`: menampilkan ikon sesuai item menu.
- `SnackBar`: menampilkan pesan sementara setelah kartu menu ditekan.

`ItemHomepage` adalah kelas model data untuk menyimpan nama, ikon, dan warna item menu, bukan widget. Hal-hal seperti `ThemeData`, `TextStyle`, `MediaQuery`, `ScaffoldMessenger`, `EdgeInsets`, dan `Colors` juga dipakai dalam kode, tetapi bukan widget; semuanya merupakan konfigurasi, utilitas, atau data pendukung widget.

3. Fungsi `MaterialApp` adalah widget tingkat atas yang menyiapkan struktur dan fitur umum aplikasi dengan desain Material. Pada proyek ini, `MaterialApp` mengatur judul aplikasi, tema warna dan Material 3, serta halaman awal melalui properti `home: MyHomePage()`. Widget ini umum dijadikan root karena menyediakan konfigurasi yang dibutuhkan halaman-halaman di bawahnya, termasuk tema dan layanan navigasi, serta menjadi konteks aplikasi bagi widget turunannya.

4. `StatelessWidget` tidak memiliki state internal yang dapat berubah selama widget hidup. Tampilan dibangun dari konfigurasi yang diberikan, sehingga cocok untuk bagian UI yang relatif tetap. `MyApp`, `MyHomePage`, `InfoCard`, dan `ItemCard` dalam proyek ini adalah `StatelessWidget`.

`StatefulWidget` memiliki objek `State` terpisah yang dapat menyimpan data yang berubah. Saat state berubah—biasanya melalui `setState`—Flutter membangun ulang bagian UI yang terkait. Gunakan `StatefulWidget` ketika tampilan perlu berubah akibat interaksi atau perubahan data, misalnya penghitung, formulir, atau pilihan menu yang tersimpan. Jika widget hanya menampilkan data tanpa mengelola perubahan state sendiri, pilih `StatelessWidget`.

5. `BuildContext` adalah referensi ke lokasi suatu widget di dalam widget tree. Flutter menggunakannya untuk menemukan informasi atau layanan yang tersedia dari widget-widget leluhur. Parameter `BuildContext context` tersedia di metode `build` dan dapat dipakai, misalnya, untuk mengambil warna tema dengan `Theme.of(context)` pada `MyHomePage`, membaca ukuran layar melalui `MediaQuery.of(context)` pada `InfoCard`, atau menemukan `ScaffoldMessenger` untuk menampilkan `SnackBar` pada `ItemCard`. Karena konteks bergantung pada posisi widget di tree, konteks yang digunakan harus berada pada bagian tree yang menyediakan layanan tersebut.

6. Hot reload menerapkan perubahan kode Dart ke aplikasi yang sedang berjalan dan membangun ulang UI tanpa menghapus state yang sedang tersimpan. Ini berguna untuk melihat perubahan tampilan dengan cepat. Hot restart memulai ulang kode Dart dari awal sehingga state aplikasi di memori direset, tetapi proses aplikasi host tetap berjalan.

Hot reload tidak selalu cukup, misalnya ketika perubahan mengharuskan `main()` atau `initState()` dijalankan ulang, mengubah inisialisasi global atau struktur state yang tidak dapat dipertahankan, atau mengubah kode native. Untuk kasus terkait inisialisasi/state, lakukan hot restart. Jika mengubah kode native Android/iOS atau konfigurasi/plugin native yang memerlukan pembangunan ulang, hentikan lalu jalankan aplikasi kembali (full restart/rebuild); hot restart saja tidak memuat ulang kode native.


## AI disclosure Tugas 8

AI digunakan untuk membantu memahami dan merangkum implementasi navigasi, drawer, layout formulir, serta validasi pada proyek, kemudian membantu menyusun dan merapikan jawaban Tugas 8. Implementasi yang menjadi rujukan terdapat di `lib/screens/menu.dart`, `lib/widgets/project_card.dart`, `lib/widgets/left_drawer.dart`, `lib/screens/project_form.dart`, dan `lib/screens/experience_form.dart`. AI juga membantu menyusun spesifikasi dan mengimplementasikan halaman formulir Pengalaman. Jawaban telah disesuaikan dengan kode proyek dan perlu ditinjau kembali oleh mahasiswa.

- [Sesi spesifikasi formulir Pengalaman](<docs/AI Disclosure/Tugas 8/session-5c368abb-ac19-4bd7-be80-0a6b4765d568.md>)
- [Sesi implementasi formulir Pengalaman](<docs/AI Disclosure/Tugas 8/session-ab26ab46-addf-48a9-ba59-548bb128b8e2.md>)


## Tugas 8
### Soal : 
1. Jelaskan perbedaan antara Navigator.push(), Navigator.pushReplacement(), dan Navigator.pop(). Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

2. Bagaimana susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.

4. Apa peran GlobalKey<FormState>, validator, dan validate() saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.

### Jawaban :
1. `Navigator.push()` menambahkan halaman baru ke atas navigation stack, sehingga halaman sebelumnya tetap berada di bawahnya dan dapat dibuka kembali dengan `pop()`. `Navigator.pushReplacement()` mengganti halaman yang sedang aktif dengan halaman baru; halaman yang diganti tidak lagi menjadi tujuan saat pengguna menekan tombol kembali. `Navigator.pop()` menutup halaman paling atas dan kembali ke halaman sebelumnya.

Pada kartu aksi `Tambah Proyek` dan `Pengalaman`, aplikasi menggunakan `Navigator.push()` dengan `MaterialPageRoute` untuk membuka `ProjectFormPage` atau `ExperienceFormPage`. Dengan demikian, pengguna dapat kembali ke halaman sebelumnya setelah selesai. Opsi `Home` pada drawer di halaman utama hanya menutup drawer dengan `Navigator.pop(context)`. Jika dipilih dari halaman formulir, handler-nya menggunakan `Navigator.popUntil(context, (route) => route.isFirst)` untuk menutup drawer dan menghapus halaman-halaman di atas route pertama, sehingga pengguna kembali ke halaman utama.

2. `Scaffold` menyediakan kerangka halaman yang konsisten, termasuk area `AppBar`, `body`, dan `drawer`. `AppBar` menampilkan judul halaman dan menjadi tempat akses drawer, sedangkan `Drawer` menyediakan navigasi yang sama—Home, Add Project, dan Pengalaman—di halaman utama maupun halaman formulir. Pemakaian struktur dan komponen bersama ini membuat navigasi terasa konsisten.

Contohnya, warna indigo dipakai pada `AppBar` halaman formulir dan tombol Simpan, serta pada header drawer. Di halaman utama, warna `AppBar` diambil dari `Theme.of(context).colorScheme.primary`, dengan skema warna aplikasi yang dibuat dari seed `Colors.indigo` di `lib/main.dart`. Dengan begitu, halaman-halaman menggunakan warna utama yang selaras.

3. Formulir disusun dengan `Column` agar kolom-kolom input dan tombol Simpan tampil berurutan dari atas ke bawah. Setiap kolom teks dibungkus `Padding` dengan jarak 8 piksel supaya elemen tidak berhimpitan dan lebih nyaman dibaca. `SingleChildScrollView` membungkus isi formulir agar pengguna dapat menggulir ke bagian bawah ketika seluruh formulir tidak muat di layar, termasuk saat ruang vertikal berkurang karena keyboard terbuka. Tanpa penggulir, sebagian kolom atau tombol dapat terpotong dan sulit dijangkau.

4. `GlobalKey<FormState>` menghubungkan widget `Form` dengan `FormState`-nya, sehingga tombol Simpan dapat meminta formulir menjalankan pemeriksaan. Setiap `validator` memeriksa nilai suatu kolom dan mengembalikan pesan kesalahan jika tidak valid, atau `null` jika valid. Pemanggilan `_formKey.currentState?.validate()` menjalankan validator-validator tersebut. Hasil `true` berarti semua pemeriksaan lolos dan proses menyimpan/ringkasan boleh dilanjutkan, sedangkan `false` membuat pesan kesalahan ditampilkan dan proses dihentikan.

Contohnya, pada formulir proyek, nama proyek yang kosong atau hanya berisi spasi ditolak karena validator memeriksa `value.trim().isEmpty`. Memilih jenis kolom atau `keyboardType` yang sesuai saja tidak cukup: pengaturan tersebut terutama membantu pengalaman memasukkan data, bukan memastikan isi memenuhi aturan aplikasi. Pengguna masih dapat menempelkan atau memasukkan nilai yang tidak sesuai, sehingga validasi tetap diperlukan.


## AI disclosure Tugas 9

AI digunakan untuk membantu meninjau implementasi BlogPost dan workflow yang sudah ada, memeriksa hasil test yang relevan, serta menyusun dan merapikan jawaban refleksi Tugas 9. AI juga membantu menambahkan instruksi setup BlogPost di README, termasuk code generation, konfigurasi `API_BASE_URL`, dan tautan repository serta deployment backend yang diberikan. Mahasiswa meninjau dan bertanggung jawab atas keakuratan jawaban serta kode final.

- [Sesi implementasi formulir Blogpost](<docs/AI Disclosure/Tugas 9/session-87c26c1b-1913-4a0b-8e51-d947bd3d5889.md>)

## Tugas 9
### Soal : 
1. Mengapa kita menggunakan @JsonSerializable(fieldRename: FieldRename.snake) dan @JsonKey(includeToJson: false) alih-alih mengirim objek Map<String, dynamic> mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

2. Mengapa Future yang diteruskan ke FutureBuilder harus diinisialisasi di dalam initState() alih-alih langsung di dalam build(), dan mengapa ApiClient sebaiknya melempar ApiException daripada mengembalikan null pada respons HTTP non-2xx?

3. Bandingkan SessionAuthentication milik Django (dari Tutorial 04/07) dengan TokenAuthentication milik DRF (dari Tutorial 10). Mengapa myportfolio_mobile menggunakan TokenAuthentication sementara SessionAuthentication tetap diaktifkan pada backend Django?

4. Jelaskan peran job build (very_good_workflows) dan build_apk dalam pipeline .github/workflows/main.yaml milikmu (termasuk pemeriksaan apa saja yang dijalankan very_good_workflows di balik layar). Mengapa berkas *.g.dart dimasukkan ke .gitignore meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

### Jawaban :
1. `@JsonSerializable(fieldRename: FieldRename.snake)` membuat generator menghasilkan fungsi untuk membaca dan menulis JSON secara konsisten. Anotasi ini juga memetakan nama properti Dart ke nama field API berformat snake_case, misalnya `pictureLink` menjadi `picture_link`. `@JsonKey(includeToJson: false)` mencegah field yang ditetapkan server, seperti `id`, masuk ke JSON saat membuat post. Ini lebih aman daripada merakit `Map<String, dynamic>` di widget, karena pemetaan field dan aturan serialisasi terpusat pada model. Salah satu bug yang dapat dicegah adalah mengirim nama field gambar yang salah, misalnya `pictureLink` alih-alih `picture_link`, sehingga backend tidak membaca URL gambar sesuai kontrak. Pengecualian field server-only juga mencegah client mengirim `id` atau nilai star yang seharusnya ditetapkan server.

2. Future daftar dibuat di `initState()` supaya pemanggilan GET tidak dibuat ulang setiap kali `build()` dipanggil. Flutter dapat membangun ulang widget karena perubahan state atau faktor UI lain; jika Future dibuat di `build()`, rebuild dapat memicu request berulang dan loading yang tidak perlu. Future baru dibuat secara eksplisit saat refresh atau Retry. `ApiClient` melempar `ApiException` untuk respons non-2xx agar kegagalan tidak disamarkan sebagai data kosong atau `null`. Exception membawa status HTTP dan pesan, sehingga UI dapat membedakan, misalnya, sesi kedaluwarsa (`401`) dari penolakan izin (`403`) dan memberi respons yang tepat.

3. `SessionAuthentication` menggunakan sesi Django yang disimpan di server dan cookie sesi pada request. Untuk request yang mengubah data, mekanisme ini juga terkait perlindungan CSRF. Cara ini cocok untuk klien web yang memakai alur sesi Django. `TokenAuthentication` mengirim token secara eksplisit melalui header `Authorization: Token <key>`, sehingga cocok untuk aplikasi mobile yang menyimpan token di `AuthState` dan mengirimkannya bersama request API. Backend dapat mengaktifkan keduanya agar klien web berbasis sesi dan klien mobile berbasis token sama-sama didukung. `myportofolio_mobile` menggunakan token karena tidak bergantung pada cookie sesi browser. Token hanya mengidentifikasi pengguna; izin backend tetap berlaku, sehingga autentikasi saja tidak otomatis memberi hak membuat BlogPost.

4. Job `build` memanggil reusable workflow `VeryGoodOpenSource/very_good_workflows`. Dengan konfigurasi workflow proyek ini, job memasang dependency, menjalankan `dart run build_runner build --delete-conflicting-outputs` melalui input `setup`, memeriksa format dengan `dart format`, menjalankan `flutter analyze` pada `lib` dan `test`, lalu menjalankan test serta menghitung coverage. Batas minimum coverage dikonfigurasi menjadi `0`, dan `*.g.dart` dikecualikan dari perhitungan coverage. Pemeriksaan opsional seperti Bloc lint dan cognitive complexity tidak diaktifkan di konfigurasi ini. Job `build_apk` berjalan setelah `build` sukses. Job ini memasang dependency, menjalankan code generation, membangun APK Android release, lalu mengunggah `app-release.apk` sebagai artefak bernama `app-release-apk`. File `*.g.dart` adalah output generator yang dapat dibuat ulang dari source model dan anotasi, jadi tidak perlu dipelihara dengan commit manual. CI tetap menjalankan generator sebelum analisis dan build sehingga file tersebut tersedia di lingkungan CI. File generated juga dikecualikan dari static analysis lewat `analysis_options.yaml`, tetapi tetap dipakai oleh aplikasi saat kompilasi.

