# Spesifikasi Formulir Pengalaman

**Status dokumen:** Selesai  
**Status implementasi:** Halaman Formulir Baru, navigasi, serta validasi dan dialog ringkasan selesai; checklist kualitas belum selesai  
**Ruang lingkup:** Spesifikasi fitur; halaman formulir, validasi input, navigasi, dan dialog ringkasan telah diimplementasikan tanpa penyimpanan permanen.

## 1. Tujuan

Menambahkan formulir **Pengalaman** untuk memasukkan satu pengalaman kerja, magang, organisasi, atau kegiatan sukarela. Formulir mengikuti pola navigasi, tampilan, dan validasi dari halaman **Tambah Proyek**. Setelah isian valid dan tombol **Simpan** ditekan, aplikasi menampilkan ringkasan semua isian dalam dialog. Data belum disimpan secara permanen.

## 2. Model bagian portofolio

Satu entri Pengalaman memiliki field berikut:

| Field | Tipe input | Wajib | Aturan |
|---|---|---:|---|
| Posisi/Jabatan | Teks satu baris | Ya | Setelah `trim`, tidak boleh kosong; maksimal 100 karakter. |
| Perusahaan/Organisasi | Teks satu baris | Ya | Setelah `trim`, tidak boleh kosong; maksimal 150 karakter. Dapat diisi perusahaan, penyelenggara magang, organisasi, atau kelompok kegiatan sukarela. |
| Lokasi | Teks satu baris | Tidak | Maksimal 100 karakter bila diisi. Nilai kosong ditampilkan sebagai “Tidak dicantumkan” pada ringkasan. |
| Tanggal mulai | Pemilih tanggal (`showDatePicker()`) | Ya | Harus berupa tanggal yang valid dan tidak boleh setelah tanggal selesai. |
| Tanggal selesai | Pemilih tanggal (`showDatePicker()`) | Kondisional | Wajib jika pengalaman tidak sedang berlangsung; tidak digunakan jika status “Masih berlangsung” aktif. Tidak boleh sebelum tanggal mulai dan tidak boleh setelah hari ini. |
| Deskripsi | Teks beberapa baris | Ya | Setelah `trim`, tidak boleh kosong; maksimal 1.000 karakter. |

Tanggal mulai tidak boleh berada di masa depan. Tanggal selesai boleh sama dengan tanggal mulai. Tanggal ditampilkan dengan format lokal yang mudah dibaca; spesifikasi tidak mengharuskan paket format tanggal tambahan.

Status **Masih berlangsung** direpresentasikan dengan kontrol pilihan (misalnya `CheckboxListTile`). Ketika aktif, tanggal selesai dinonaktifkan/dikosongkan dan ringkasan menampilkan “Masih berlangsung”. Ketika tidak aktif, tanggal selesai harus dipilih.

## 3. Navigasi dan struktur halaman

### 3.1 Halaman formulir

- Buat halaman baru dalam file Dart tersendiri di `lib/screens/`, dengan nama yang konsisten, misalnya `experience_form.dart` dan kelas `ExperienceFormPage`.
- Halaman harus menggunakan `StatefulWidget`, `Form`, dan `GlobalKey<FormState>`.
- Gunakan `Scaffold` dan `AppBar` dengan tema yang konsisten dengan halaman utama. Judul halaman: **Form Pengalaman**.
- Gunakan `SingleChildScrollView` atau pola gulir setara agar seluruh input dan tombol **Simpan** dapat dijangkau pada layar sempit maupun saat papan ketik tampil.
- Gunakan drawer yang sama dengan halaman utama dan formulir Tambah Proyek.
- Tombol kembali bawaan perangkat/browser harus kembali ke halaman sebelumnya.

### 3.2 Kartu aksi di halaman utama

Tambahkan kartu aksi **Pengalaman** pada kisi menu halaman utama. Menekan kartu harus membuka `ExperienceFormPage` dengan `Navigator.push()`. Kartu **Tambah Proyek** dan opsi yang sudah ada tidak boleh hilang atau berubah perilakunya.

### 3.3 Opsi drawer

Pertahankan opsi **Home** dan **Add Project**, lalu tambahkan opsi **Pengalaman**. Opsi baru membuka formulir Pengalaman. Drawer harus dapat digunakan dari halaman utama maupun halaman formulir.

- Dari halaman utama, **Home** menutup drawer dan tetap berada di halaman utama.
- Dari halaman formulir Pengalaman, **Home** membawa pengguna kembali ke halaman utama. Gunakan navigasi yang sesuai dengan pola drawer formulir yang ada (kembali sampai route utama) agar alur ini juga dapat diuji di Chrome.
- **Add Project** tetap membuka atau kembali ke formulir Tambah Proyek sesuai konteks navigasi drawer yang sudah ada.
- Memilih **Pengalaman** saat berada di halaman formulir Pengalaman tidak boleh menumpuk salinan halaman yang tidak diperlukan; cukup tutup drawer atau gunakan kembali halaman yang sudah terbuka.

## 4. Validasi dan perilaku Simpan

1. Tombol **Simpan** memanggil `FormState.validate()`.
2. Semua validasi ditampilkan pada kolom terkait; teks yang hanya berisi spasi dianggap kosong.
3. Validasi panjang menghitung karakter setelah input dinormalisasi sesuai kebutuhan. Teks yang melebihi batas ditolak dengan pesan yang menjelaskan batasnya.
4. Pilihan tanggal harus divalidasi termasuk hubungan tanggal mulai, tanggal selesai, dan status masih berlangsung.
5. Jika satu atau lebih input tidak valid, tampilkan pesan kesalahan dan jangan membuka dialog.
6. Hanya jika seluruh input valid, tampilkan `AlertDialog` menggunakan `showDialog()`.
7. Dialog menampilkan seluruh field: posisi/jabatan, perusahaan/organisasi, lokasi, tanggal mulai, tanggal selesai atau status masih berlangsung, serta deskripsi.
8. Sediakan tombol **Tutup** atau **OK** untuk menutup dialog dan kembali ke formulir. Mengikuti pola formulir Tambah Proyek saat ini, setelah konfirmasi formulir dapat direset untuk entri berikutnya.
9. Belum ada penyimpanan permanen, model persistensi, atau daftar pengalaman dalam ruang lingkup tugas ini. Dialog ringkasan bukan bukti bahwa data tersimpan.

## 5. Panduan implementasi

Berkas yang kemungkinan perlu disentuh ketika implementasi dimulai:

- `lib/screens/experience_form.dart` — halaman formulir baru.
- `lib/screens/menu.dart` — kartu aksi dan navigasi dari halaman utama.
- `lib/widgets/left_drawer.dart` — callback dan opsi drawer baru.
- `lib/screens/project_form.dart` — hanya jika integrasi callback drawer bersama perlu disesuaikan; pertahankan fitur Tambah Proyek.
- `test/` — pengujian widget untuk formulir dan alur navigasi.

Daftar ini adalah perkiraan berdasarkan struktur repository saat spesifikasi disusun. Tidak ada model Pengalaman atau pola persistensi khusus Pengalaman di repository saat ini. Tidak ditemukan dokumentasi Tutorial 09 di repository; gunakan perilaku drawer dan formulir Tambah Proyek yang sudah ada sebagai referensi kode.

## 6. Progress checklist

### Halaman Formulir Baru — selesai

- [x] Buat halaman Pengalaman tersendiri di `lib/screens/` menggunakan `StatefulWidget`, `Form`, dan `GlobalKey<FormState>`.
- [x] Tambahkan input sesuai model Pengalaman beserta validasi wajib, panjang teks, dan aturan tanggal.
- [x] Gunakan `Scaffold`/`AppBar` yang konsisten dan tata letak yang tetap dapat digulir pada layar sempit atau saat keyboard tampil.

### Navigasi dari Halaman Utama dan Drawer — selesai

- [x] Tambahkan kartu aksi yang membuka formulir dengan `Navigator.push()`.
- [x] Tambahkan opsi Pengalaman pada drawer yang sama; pertahankan Home dan Add Project.
- [x] Pastikan drawer tersedia pada halaman formulir, opsi Home kembali ke halaman utama, dan tombol kembali perangkat tetap berfungsi.

### Validasi dan Dialog Ringkasan — selesai

- [x] Tombol Simpan memanggil `FormState.validate()` dan menampilkan kesalahan pada input yang tidak valid.
- [x] Setelah semua input valid, tampilkan seluruh isian dalam `AlertDialog` melalui `showDialog()`.
- [x] Sediakan tombol Tutup atau OK untuk kembali ke formulir.

### Kualitas Kode dan Repositori — belum dimulai

- [x] Uji akses melalui kartu dan drawer, input valid/tidak valid, serta navigasi kembali ke halaman utama.
- [x] Jalankan `flutter analyze` dari direktori utama dan selesaikan semua temuan analisis.
- [x] Memperbarui README.md dengan jawaban reflektif dan keterangan penggunaan AI sesuai ketentuan tugas.
- [x] Melakukan git add, git commit, dan git push ke repositori GitHub publik yang sama dengan Tugas 7.
