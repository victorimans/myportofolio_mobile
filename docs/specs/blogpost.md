# Spesifikasi BlogPost

**Status dokumen:** Siap menjadi acuan implementasi
**Status implementasi:** Belum diimplementasikan pada aplikasi mobile
**Ruang lingkup:** Menggantikan fitur Pengalaman pada aplikasi mobile dengan fitur Blog yang membaca dan mengelola BlogPost melalui API DRF. Dokumen ini tidak mengubah backend atau kontrak API.

## 1. Tujuan dan batas fitur

Aplikasi mobile menyediakan bagian **Blog** untuk membaca tulisan portofolio dan, bagi pengguna yang berhak, membuat, mengedit, menghapus, atau memberi/mencabut star pada BlogPost. Blog menggantikan fitur Pengalaman pada kartu menu utama dan drawer mobile. Fitur Project yang sudah ada tetap dipertahankan.

BlogPost adalah tulisan dengan judul, isi, kategori, tautan gambar opsional, dan waktu pembuatan dari server. BlogPost berbeda dari catatan Pengalaman kerja dan dari Project.

Fitur baca bersifat publik. API backend juga menyediakan operasi tulis dan star, tetapi operasi tersebut memerlukan session authentication dan CSRF. Endpoint login token DRF yang saat ini tersedia tidak cukup untuk operasi itu. Penyediaan session/CSRF pada mobile merupakan prasyarat integrasi di luar ruang lingkup implementasi fitur ini; jangan menganggap operasi mutasi siap hanya karena pengguna memiliki token.

## 2. Model BlogPost dan kontrak data

Representasi response API:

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

| Field | Tipe/domain | Aturan dan sumber nilai |
|---|---|---|
| `id` | Integer | Dibuat oleh server; read-only. |
| `title` | String | Wajib setelah spasi tepi dipangkas dan tag HTML dihapus; maksimum 255 karakter sesuai model backend. |
| `content` | String | Wajib setelah spasi tepi dipangkas dan tag HTML dihapus. Tidak ada batas panjang tambahan yang ditetapkan backend; jangan menyalin batas lama form Pengalaman. |
| `category` | String enum | Salah satu `ai`, `dsa`, `web-development`, `career`, `personal`; default backend `ai`. UI menampilkan label yang mudah dibaca dan mengirim nilai enum. |
| `picture_link` | URL nullable/opsional | Boleh kosong atau null. Jika diisi harus berupa URL valid. Ini tautan gambar, bukan upload file. |
| `created_at` | Timestamp | Diisi server; read-only. |
| `star_count` | Integer | Dihitung server; read-only. |
| `is_starred` | Boolean | Status star pengguna yang mengirim request menurut autentikasi backend; read-only. Untuk pengguna anonim, backend mengembalikan `false`. |

Backend menghapus tag HTML dari `title` dan `content`, lalu memeriksa agar nilainya tidak kosong setelah trim. Aplikasi menggunakan input teks biasa dan menampilkan nilai sebagai teks, bukan merender konten sebagai HTML.

Response BlogPost tidak memuat identitas pengguna yang memberi star. Jangan menampilkan atau mengasumsikan adanya daftar nama pemberi star.

## 3. Endpoint DRF yang digunakan

Semua path berada di bawah `<BASE_URL>/api/v1/`. Request/response memakai JSON. Endpoint koleksi mengembalikan array JSON langsung (bukan objek `results`) dan tidak memakai pagination.

| Tujuan | Method dan path | Akses/hasil |
|---|---|---|
| Daftar dan pencarian | `GET /blog-posts/?title=<query>` | Publik; array diurutkan `title`, lalu `id`. Query `title` opsional, dipangkas dan dicari sebagai substring case-insensitive. |
| Detail | `GET /blog-posts/<id>/` | Publik; satu BlogPost atau `404`. ID integer. |
| Buat | `POST /blog-posts/` | Superuser; session authentication dan CSRF; sukses `201`. |
| Edit penuh | `PUT /blog-posts/<id>/` | Superuser atau anggota grup persis `Editor`; session + CSRF; semua field input yang ingin dipertahankan harus dikirim. |
| Edit sebagian | `PATCH /blog-posts/<id>/` | Superuser atau anggota grup persis `Editor`; session + CSRF; kirim hanya field yang diubah. |
| Hapus | `DELETE /blog-posts/<id>/` | Superuser; session + CSRF; sukses `204 No Content`. |
| Toggle star | `POST /blog-post/<id>/star/` | Pengguna dengan session terautentikasi dan CSRF; sukses mengembalikan BlogPost yang diperbarui. Path star memakai `blog-post/` tunggal. |

Star adalah operasi **toggle**, bukan operasi set eksplisit. Request sukses pertama menambah star bila belum ada atau menghapusnya bila sudah ada. Jangan mengulang otomatis POST setelah timeout/error karena request pertama mungkin telah berhasil di server.

### 3.1 Prasyarat autentikasi mutasi

View BlogPost dan star secara eksplisit hanya menggunakan `SessionAuthentication`. Session auth pada request yang mengubah data memerlukan CSRF. Token dari `POST /auth/token/` tidak diterima oleh view-view tersebut.

Spesifikasi mengasumsikan operasi tulis/star dapat diaktifkan hanya setelah aplikasi memiliki mekanisme session + CSRF yang sah dan menyertakan cookie/header yang dibutuhkan. Mekanisme memperoleh, menyimpan, memperbarui, atau mengakhiri session tidak termasuk dalam fitur BlogPost ini. Sampai prasyarat tersebut dipenuhi:

- fitur baca daftar dan detail tetap dapat digunakan publik;
- UI tidak boleh menjanjikan create/edit/delete/star yang tidak dapat diautentikasi;
- jangan mengirim token DRF seolah-olah token itu memberi akses ke mutasi BlogPost;
- server tetap menjadi otoritas akhir izin; tangani penolakan autentikasi/permission dengan pesan yang jelas.

Backend tidak menyediakan endpoint di kontrak ini untuk mengetahui role pengguna mobile. Jika status superuser/Editor tidak diketahui aplikasi, kontrol edit/hapus tidak boleh ditampilkan sebagai hak yang sudah terverifikasi. Permintaan yang ditolak server tidak boleh mengubah data yang ditampilkan seolah-olah mutasi sukses.

## 4. Navigasi dan struktur halaman

### 4.1 Akses dari halaman utama dan drawer

- Ganti item **Pengalaman** pada kisi menu utama dengan kartu **Blog**.
- Ganti opsi **Pengalaman** pada drawer dengan **Blog**.
- Keduanya membuka halaman daftar BlogPost menggunakan navigasi halaman yang konsisten dengan alur Project.
- Jika halaman daftar Blog sudah terbuka, memilih Blog dari drawer tidak menumpuk salinan halaman daftar yang tidak diperlukan.
- Opsi Home dan Add Project tetap tersedia dan mempertahankan perilakunya. Dari halaman Blog, Home kembali ke halaman utama; tombol kembali perangkat/browser kembali ke halaman sebelumnya.
- Jangan mengubah kartu Lihat Proyek, Tambah Proyek, Logout, atau alur Project sebagai bagian dari penggantian ini.

### 4.2 Halaman daftar Blog

Halaman daftar mengambil data dari `GET /api/v1/blog-posts/`. Tampilkan setiap post sebagai kartu/list item yang sekurang-kurangnya memuat:

- judul;
- kategori dengan label yang mudah dibaca;
- tanggal pembuatan yang diformat agar mudah dibaca;
- gambar dari `picture_link` bila tersedia, dengan tata letak pengganti yang wajar bila kosong atau gagal dimuat;
- cuplikan isi yang dipotong untuk menjaga daftar tetap ringkas;
- jumlah star dan status star pengguna bila data tersedia dari response.

Memilih item membuka halaman detail untuk BlogPost tersebut. Pencarian judul mengirim query opsional `title` ke endpoint daftar; trim input kosong dan tampilkan daftar biasa tanpa query. Karena backend mengurutkan berdasarkan judul lalu ID, jangan mengasumsikan urutan terbaru. Jangan menambahkan pagination klien/server yang tidak didukung kontrak ini.

Halaman daftar menyediakan:

- indikator loading selama pengambilan data;
- keadaan kosong dengan pesan bahwa belum ada BlogPost yang cocok (termasuk saat hasil pencarian kosong);
- keadaan error dengan pesan yang dapat dipahami serta aksi coba lagi;
- pull-to-refresh untuk mengambil ulang daftar;
- perilaku pencarian yang tetap memungkinkan pengguna menghapus query dan kembali ke daftar penuh.

Request baru untuk query terbaru harus menentukan hasil yang ditampilkan; hasil request pencarian yang lebih lama tidak boleh menimpa hasil query yang lebih baru.

### 4.3 Halaman detail BlogPost

Halaman detail menampilkan:

- judul;
- kategori;
- tanggal pembuatan dari server;
- gambar jika `picture_link` tersedia;
- konten penuh;
- `star_count` dan `is_starred` dari response.

Detail dapat menggunakan data item daftar untuk tampilan awal, tetapi harus menangani loading/error bila mengambil detail dari `GET /api/v1/blog-posts/<id>/`. Tombol kembali membawa pengguna ke daftar dan mempertahankan konteks pencarian/posisi daftar bila memungkinkan.

Tampilkan kontrol edit/hapus hanya bagi pengguna yang diketahui memiliki izin sesuai kontrak backend. Star hanya dapat dilakukan bila session yang memenuhi syarat tersedia; untuk pengguna tanpa session, status dapat dibaca tetapi tidak dapat diubah.

## 5. Formulir create dan edit

Create dan edit menggunakan halaman formulir BlogPost. Form mengikuti pola visual serta navigasi aplikasi mobile yang sudah ada, menggunakan layout yang dapat digulir pada layar sempit atau saat keyboard tampil.

| Input | Jenis kontrol | Wajib | Validasi/perilaku |
|---|---|---:|---|
| Judul | Teks satu baris | Ya | Trim tepi; tidak kosong; maksimum 255 karakter. Tolak input hanya-spasi. |
| Isi | Teks beberapa baris | Ya | Trim tepi; tidak kosong. Tidak menetapkan batas karakter klien yang tidak ada di kontrak backend. |
| Kategori | Dropdown/pemilih | Ya | Hanya enum backend; nilai awal `ai` untuk post baru. |
| Tautan gambar | Teks satu baris | Tidak | Kosong diperbolehkan; bila diisi harus URL valid. Tidak ada pemilih file atau multipart upload. |

Form edit mengisi nilai saat ini. Simpan perubahan dengan `PATCH /blog-posts/<id>/` dan kirim hanya field yang berubah. Jika implementasi memilih `PUT`, semua field writable yang ingin dipertahankan wajib disertakan. Jangan mengirim atau mengedit `id`, `created_at`, `star_count`, atau `is_starred` sebagai field writable.

### 5.1 Submit dan hasil operasi

- Sebelum request, jalankan validasi field dan tampilkan pesan pada field terkait.
- Buat post memakai `POST /blog-posts/`; edit memakai `PATCH` seperti di atas.
- Mutasi hanya dicoba jika prasyarat session + CSRF tersedia dan pengguna memiliki izin yang diperlukan.
- Tampilkan loading pada tombol/form dan cegah submit ganda selama request aktif.
- Setelah sukses, gunakan objek server hasil response, tutup form/kembali ke detail, dan perbarui daftar/detail agar data baru tercermin.
- Jika validasi/server/auth/network gagal, tampilkan error yang sesuai, pertahankan isi form, dan jangan menganggap data tersimpan.
- Response validasi `400` dipetakan ke field bila tersedia; penolakan permission/session ditampilkan sebagai masalah akses/autentikasi, bukan kesalahan validasi input.

## 6. Edit, hapus, dan star

### 6.1 Edit

- Hanya superuser atau anggota grup `Editor` yang dapat mengedit.
- Gunakan `PATCH` untuk field yang berubah.
- Setelah response sukses, perbarui detail dan item daftar dari objek response.
- Jika request gagal, pertahankan data lama dan tampilkan error.

### 6.2 Hapus

- Hanya superuser yang dapat menghapus.
- Sebelum request, tampilkan dialog konfirmasi yang menyebut post yang akan dihapus.
- Hanya setelah `DELETE` sukses (`204 No Content`) hapus item dari daftar dan keluar dari halaman detail bila terbuka.
- Jangan decode body JSON untuk `204`.
- Jika request gagal, pertahankan item/post pada UI dan tampilkan error.

### 6.3 Star/unstar

- Endpoint aktual: `POST /api/v1/blog-post/<id>/star/` (path `blog-post` tunggal).
- Hanya aktif jika session + CSRF tersedia; satu tap memicu satu request.
- Nonaktifkan kontrol selama request berlangsung agar tap tidak mengirim toggle ganda.
- Perbarui jumlah/status hanya berdasarkan response sukses server.
- Jika gagal, pertahankan nilai sebelum request dan tampilkan error. Jangan melakukan retry otomatis pada toggle.

## 7. Error dan kasus tepi

- `400 Bad Request`: tampilkan validasi yang dikembalikan server; jangan menganggap title/content telah disimpan.
- `401`/`403`: session tidak tersedia/tidak valid, CSRF gagal, atau role tidak berhak. Beri penjelasan yang sesuai dan pertahankan data lokal/form.
- `404`: post tidak ditemukan atau sudah dihapus; berikan jalur kembali ke daftar dan muat ulang bila relevan.
- `5xx`, timeout, atau gangguan jaringan: tampilkan error dan aksi retry yang aman. Untuk operasi toggle star, jangan mengirim ulang otomatis karena hasil request mungkin ambigu.
- URL gambar kosong, tidak valid, atau gagal dimuat tidak boleh merusak layout atau menghalangi pembacaan teks.
- Timestamp dibaca sebagai waktu dari server dan diformat untuk tampilan lokal; jangan menggunakan tanggal lokal perangkat sebagai pengganti `created_at`.
- List adalah array langsung. Decoder tidak boleh mengharapkan pembungkus `results`.

## 8. Panduan implementasi

Berkas berikut kemungkinan perlu disentuh saat spesifikasi diimplementasikan; daftar ini bukan bukti bahwa perubahan sudah dibuat:

- `lib/models/blog_post.dart` (dan serialisasi yang diperlukan) — model BlogPost serta pemetaan nama field snake_case.
- `lib/services/api_client.dart` — operasi daftar/search, detail, create, patch, delete, dan star BlogPost; gunakan session/CSRF sesuai dukungan klien yang benar-benar tersedia.
- `lib/screens/blog_list_screen.dart` — daftar, pencarian, refresh, loading/error/empty.
- `lib/screens/blog_detail_screen.dart` — detail, star, serta aksi yang diizinkan.
- `lib/screens/blog_post_form.dart` — create/edit dan validasi.
- `lib/screens/menu.dart` dan `lib/widgets/project_card.dart` — ganti target kartu Pengalaman menjadi Blog tanpa mengubah aksi lain.
- `lib/widgets/left_drawer.dart`, `lib/screens/project_form.dart`, dan `lib/screens/project_list_screen.dart` — ganti callback/opsi drawer Pengalaman menjadi Blog sambil mempertahankan Home dan Add Project.
- `test/` — pengujian model/API, validasi form, daftar/detail, izin/interaksi, state error, dan navigasi.

Sesuaikan nama file/kelas dengan konvensi repository saat implementasi. Perubahan integrasi session/CSRF yang belum tersedia harus direncanakan terpisah dan tidak boleh disamarkan sebagai dukungan token.

## 9. Kriteria penerimaan

### Navigasi

- [ ] Kartu utama menampilkan Blog sebagai pengganti Pengalaman dan membuka daftar BlogPost.
- [ ] Drawer menampilkan Blog sebagai pengganti Pengalaman dan membuka daftar tanpa menumpuk route duplikat.
- [ ] Home, Add Project, Lihat Proyek, Tambah Proyek, dan Logout tetap berfungsi seperti sebelumnya.
- [ ] Tombol kembali dari detail/form kembali ke konteks Blog sebelumnya.

### Baca dan cari

- [ ] Daftar membaca array langsung dari endpoint BlogPost dan memetakan integer ID serta seluruh field response.
- [ ] Daftar menampilkan judul, kategori, tanggal, gambar opsional, cuplikan isi, dan informasi star.
- [ ] Pencarian mengirim query `title`; query kosong memuat daftar penuh; hasil query lama tidak mengganti hasil terbaru.
- [ ] Detail menampilkan konten lengkap dan semua field publik tanpa identitas pemberi star.
- [ ] Loading, error/retry, empty, refresh, dan URL gambar gagal ditangani.
- [ ] Urutan daftar mengikuti backend (title lalu ID); tidak ada asumsi pagination atau urutan terbaru.

### Tulis dan izin

- [ ] Form create/edit memvalidasi title, content, kategori, dan URL gambar sesuai kontrak.
- [ ] Create mengirim field writable dan menggunakan response server setelah sukses.
- [ ] Edit menggunakan PATCH untuk perubahan parsial; PUT, bila dipilih, menyertakan semua field writable yang perlu dipertahankan.
- [ ] `id`, `created_at`, dan nilai star tidak dapat diedit.
- [ ] Hapus meminta konfirmasi dan memperbarui UI hanya setelah sukses.
- [ ] Star memakai path singular yang tepat, satu POST per aksi, dan memperbarui state hanya dari response sukses.
- [ ] Operasi mutasi tidak mengandalkan token DRF saja; sampai session + CSRF tersedia, UI tidak menjanjikan bahwa operasi tersebut dapat dilakukan.
- [ ] Kegagalan validasi, permission, autentikasi, atau jaringan mempertahankan data dan menampilkan error yang sesuai.

### Verifikasi

- [ ] Tambahkan test untuk serialisasi/model, permintaan API dan status response, validasi form, daftar/detail, role/error, star toggle, delete, serta navigasi.
- [ ] Jalankan test dan `flutter analyze`; catat hasil hanya setelah benar-benar dijalankan.
