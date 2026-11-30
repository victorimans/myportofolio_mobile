# Spesifikasi dan Progress Formulir Pengalaman di docs/

**Session ID:** ses_df985fd95ffeGQeM1TrO0J3i7W
**Created:** 11/23/2026, 10:36:29 AM
**Updated:** 11/23/2026, 10:50:15 AM

---

## User

@grill-with-docs kita sudah membuat formulir Tambah Proyek. Pada tugas ini, kita akan menerapkan pola navigasi, layout, dan validasi dari tutorial untuk membuat halaman formulir baru, misalnya Edukasi, Pengalaman, atau Sertifikasi. Sesuaikan nama halaman dan field formulir dengan model bagian tersebut. Tambahkan kartu aksi dan opsi baru di drawer untuk membuka formulir. Setelah input lolos validasi dan tombol Simpan ditekan, tampilkan ringkasan isian dalam dialog.

Checklist minimal untuk tugas ini:

Halaman Formulir Baru
Membuat halaman formulir baru dalam berkas Dart tersendiri di lib/screens/. Gunakan StatefulWidget, Form, dan GlobalKey<FormState>.
Menyediakan minimal tiga input yang sesuai dengan model bagian portofolio yang dipilih. Gunakan widget input yang sesuai dengan tipe datanya. Misalnya, gunakan TextFormField untuk nama institusi atau showDatePicker() untuk tanggal jika model memiliki atribut tanggal.
Memvalidasi setiap input sesuai aturan model. Tolak isian wajib yang kosong atau hanya berisi spasi. Periksa batas panjang, format URL, atau urutan tanggal jika aturan tersebut berlaku untuk input yang digunakan.
Menggunakan Scaffold dan AppBar dengan tema yang konsisten dengan halaman utama. Susun formulir agar semua input dan tombol Simpan tetap dapat dijangkau pada layar sempit atau saat papan ketik tampil.
Navigasi dari Halaman Utama dan Drawer
Menambahkan kartu aksi di halaman utama untuk membuka formulir baru menggunakan Navigator.push(). Setelah formulir dibuka dari kartu aksi, pengguna dapat kembali dengan tombol kembali bawaan perangkat jika tersedia.
Menambahkan opsi untuk membuka formulir baru pada drawer dari Tutorial 09. Pertahankan opsi Home dan Add Project, lalu gunakan drawer yang sama di halaman formulir baru.
Memastikan opsi baru di drawer membuka formulir yang sesuai dan opsi Home dari halaman formulir membawa pengguna ke halaman utama. Gunakan opsi Home untuk menguji alur kembali saat menjalankan aplikasi di Chrome.
Validasi dan Dialog Ringkasan
Menyediakan tombol Simpan yang memanggil FormState.validate(). Jika ada input yang tidak valid, tampilkan pesan kesalahan pada kolom terkait.
Menampilkan semua isian dalam AlertDialog melalui showDialog() hanya setelah seluruh input lolos validasi.
Menyediakan tombol Tutup atau OK untuk menutup dialog dan kembali ke formulir.
Kualitas Kode dan Repositori
Menguji akses formulir dari kartu dan drawer, penyimpanan dengan input valid dan tidak valid, serta navigasi kembali ke halaman utama.
Menjalankan flutter analyze dari direktori utama proyek dan menyelesaikan temuan analisis.  

Aku ingin menambahkan "Pengalaman", tugasmu adalah membuat sebuah file markdown file yang kamu taruh di @docs\ , sebagai spesifikasi filenya dan progress check dari semua tahapan yang ingin dibuat dalam spesifikasinya.

---

## Assistant

Saya sudah menelusuri kode: belum ada model atau halaman **Pengalaman**. Form **Tambah Proyek** menyimpan input hanya sementara lalu menampilkan dialog ringkasan; drawer saat ini memuat **Home** dan **Add Project**. Jadi spesifikasi Pengalaman perlu menetapkan field-nya, bukan menyalin model yang sudah ada.

❓ **Q1 — Batas pekerjaan**: Apakah pada tahap ini saya hanya membuat dokumen spesifikasi Markdown di `docs/`, tanpa mengubah kode aplikasi?  
➡️ **Rekomendasi:** Ya—dokumen ini menjadi rencana implementasi; kode dibuat pada tahap berikutnya.

---

❓ **Q2 — Field Pengalaman**: Field apa yang perlu dimiliki satu entri pengalaman? Sebagai usulan awal: **jabatan/posisi**, **nama perusahaan/organisasi**, **lokasi** (opsional), **tanggal mulai**, **tanggal selesai atau masih berlangsung**, dan **deskripsi**.  
➡️ **Rekomendasi:** Gunakan keenam field tersebut; posisi, organisasi, tanggal mulai, dan deskripsi wajib. Lokasi opsional; status “masih berlangsung” menggantikan tanggal selesai.

---

❓ **Q3 — Cakupan pengalaman**: Apakah “Pengalaman” hanya mencakup pengalaman kerja, atau juga magang, organisasi, dan kegiatan sukarela?  
➡️ **Rekomendasi:** Cakup kerja, magang, organisasi, dan sukarela; field organisasi dan deskripsi cukup fleksibel untuk semuanya.

---

❓ **Q4 — Lokasi dan nama menu**: Apakah kartu aksi dan opsi drawer sama-sama diberi label **Pengalaman**, dengan tombol Home dan Add Project tetap dipertahankan?  
➡️ **Rekomendasi:** Ya, gunakan label **Pengalaman** di keduanya agar jalur aksesnya konsisten.

---

❓ **Q5 — Lokasi dan bahasa dokumen**: Saya menyarankan `docs/specs/pengalaman.md`, berbahasa Indonesia, dengan checklist tahapan dan status awal yang belum selesai untuk pekerjaan implementasi. Apakah format ini sesuai?  
➡️ **Rekomendasi:** Ya; tandai dokumen spesifikasi sebagai selesai setelah dibuat, sementara tahapan kode, pengujian, dan analisis tetap belum dimulai.  

Menunggu keputusanmu untuk pertanyaan-pertanyaan ini.Saya sudah mengajukan lima keputusan yang diperlukan untuk menyusun spesifikasi. Saya akan menunggu jawabanmu sebelum membuat file Markdown.

---

## User

Ya untuk semuanya 

---

## User

Ya untuk semuanya, buatkan file markdownhya saja tanpa melakukan implementasinya

---

## Assistant

Terima kasih. Sebelum menulis spesifikasi, masih ada dua detail yang belum ditetapkan, karena repo belum memiliki model Pengalaman yang menentukan batas field maupun perilaku penyimpanan.

❓ **Q1 — Batas panjang input**: Apakah spesifikasi perlu menetapkan batas panjang untuk teks?  
➡️ **Rekomendasi:** Ya—Posisi 100 karakter, Organisasi 150, Lokasi 100, dan Deskripsi 1.000. Posisi, organisasi, dan deskripsi wajib; lokasi opsional.

---

❓ **Q2 — Arti tombol Simpan**: Apakah tombol Simpan cukup memvalidasi input lalu menampilkan ringkasan dalam dialog, tanpa menyimpan entri secara permanen?  
➡️ **Rekomendasi:** Ya—ikuti pola formulir Tambah Proyek yang sudah ada.  

Setelah ini saya akan membuat file spesifikasi saja di `docs/specs/pengalaman.md`; kode aplikasi tidak akan diubah.

---

## User

ya untuk semuanya

---

## Assistant

File spesifikasi sudah dibuat di [`docs/specs/pengalaman.md`](docs/specs/pengalaman.md). Isinya mencakup model field Pengalaman, aturan validasi dan tanggal, navigasi kartu dan drawer, dialog ringkasan, serta checklist progress untuk implementasi dan pengujian.

Sesuai permintaan, saya hanya membuat file Markdown dan tidak mengubah kode aplikasi.

---

## User

buat untuk checknya untuk seminimal mungkin ada Halaman Formulir Baru
Membuat halaman formulir baru dalam berkas Dart tersendiri di lib/screens/. Gunakan StatefulWidget, Form, dan GlobalKey<FormState>.
Menyediakan minimal tiga input yang sesuai dengan model bagian portofolio yang dipilih. Gunakan widget input yang sesuai dengan tipe datanya. Misalnya, gunakan TextFormField untuk nama institusi atau showDatePicker() untuk tanggal jika model memiliki atribut tanggal.
Memvalidasi setiap input sesuai aturan model. Tolak isian wajib yang kosong atau hanya berisi spasi. Periksa batas panjang, format URL, atau urutan tanggal jika aturan tersebut berlaku untuk input yang digunakan.
Menggunakan Scaffold dan AppBar dengan tema yang konsisten dengan halaman utama. Susun formulir agar semua input dan tombol Simpan tetap dapat dijangkau pada layar sempit atau saat papan ketik tampil.
Navigasi dari Halaman Utama dan Drawer
Menambahkan kartu aksi di halaman utama untuk membuka formulir baru menggunakan Navigator.push(). Setelah formulir dibuka dari kartu aksi, pengguna dapat kembali dengan tombol kembali bawaan perangkat jika tersedia.
Menambahkan opsi untuk membuka formulir baru pada drawer dari Tutorial 09. Pertahankan opsi Home dan Add Project, lalu gunakan drawer yang sama di halaman formulir baru.
Memastikan opsi baru di drawer membuka formulir yang sesuai dan opsi Home dari halaman formulir membawa pengguna ke halaman utama. Gunakan opsi Home untuk menguji alur kembali saat menjalankan aplikasi di Chrome.
Validasi dan Dialog Ringkasan
Menyediakan tombol Simpan yang memanggil FormState.validate(). Jika ada input yang tidak valid, tampilkan pesan kesalahan pada kolom terkait.
Menampilkan semua isian dalam AlertDialog melalui showDialog() hanya setelah seluruh input lolos validasi.
Menyediakan tombol Tutup atau OK untuk menutup dialog dan kembali ke formulir.
Kualitas Kode dan Repositori
Menguji akses formulir dari kartu dan drawer, penyimpanan dengan input valid dan tidak valid, serta navigasi kembali ke halaman utama.
Menjalankan flutter analyze dari direktori utama proyek dan menyelesaikan temuan analisis.  dibagi menjadi beberapa bagian

---

## Assistant

Checklist di [`docs/specs/pengalaman.md`](docs/specs/pengalaman.md) sudah diringkas dan dibagi menjadi empat bagian sesuai permintaan: **Halaman Formulir Baru**, **Navigasi dari Halaman Utama dan Drawer**, **Validasi dan Dialog Ringkasan**, serta **Kualitas Kode dan Repositori**. Semua item implementasi tetap berstatus belum dimulai.
