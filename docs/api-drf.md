# Referensi API Django REST Framework

Dokumen ini menjelaskan API DRF yang diimplementasikan backend `myportofolio` dan dapat digunakan oleh aplikasi `myportofolio_mobile`. Kontrak di bawah mengikuti kode backend saat ini; endpoint `/api/v1/` berbeda dari endpoint web atau JSON lama di luar prefix tersebut.

## Dasar

- **Base URL:** `<BASE_URL>` adalah host backend tanpa garis miring penutup. Contoh path lengkap: `<BASE_URL>/api/v1/projects/`.
- **Format:** request dan response JSON, kecuali response tanpa body (`204 No Content`). Kirim `Accept: application/json`; untuk body JSON, kirim `Content-Type: application/json`.
- **Daftar:** endpoint koleksi mengembalikan array JSON langsung, bukan objek `results`. Tidak ada pagination yang dikonfigurasi pada view ini.
- **Urutan:** project dan blog post diurutkan berdasarkan `title`, lalu `id`.
- **Pencarian:** endpoint koleksi menerima query opsional `title`; nilai dipangkas spasi luarnya dan dicari sebagai substring tanpa membedakan huruf besar/kecil (`icontains`). Contoh: `?title=mobile%20app`.
- **Upload gambar:** API tidak menerima unggahan file/multipart. Gambar dikirim sebagai URL melalui `project_image_url` atau `picture_link`.

## Autentikasi dan hak akses

Backend global mengaktifkan `SessionAuthentication` dan `TokenAuthentication`, tetapi view resource project/blog dan star secara khusus hanya mengaktifkan `SessionAuthentication`. Login token dan logout menggunakan konfigurasi autentikasi global.

| Operasi | Hak akses aktual |
|---|---|
| `GET`/`HEAD` koleksi atau detail | Publik; `is_starred` bernilai `false` untuk pengguna anonim. |
| `POST` koleksi (buat) | Superuser; view memakai session auth saja. |
| `PUT`/`PATCH` detail | Superuser atau pengguna anggota grup bernama persis `Editor`; view memakai session auth saja. |
| `DELETE` detail | Superuser; view memakai session auth saja. |
| `POST` star | Pengguna terautentikasi dengan session; view memakai session auth saja. |
| `POST /auth/token/` | Kredensial username/password yang valid; mengembalikan token. |
| `POST /auth/logout/` | Memerlukan autentikasi; token yang terautentikasi dihapus jika tersedia. |

Session auth melindungi request yang mengubah data dengan CSRF. Sementara itu, `Authorization: Token <token>` yang dikirim mobile **tidak mengautentikasi** operasi create/update/delete/star karena operasi itu hanya memakai `SessionAuthentication`. Login token yang berhasil tidak berarti token tersebut dapat dipakai pada operasi-operasi tersebut.

## Endpoint autentikasi

### `POST /api/v1/auth/token/`

Meminta token menggunakan kredensial akun.

Request:

```json
{
  "username": "nama_pengguna",
  "password": "kata_sandi"
}
```

Response sukses `200 OK`:

```json
{
  "token": "<token>"
}
```

Kredensial tidak valid ditolak oleh endpoint autentikasi DRF.

### `POST /api/v1/auth/logout/`

Menghapus token yang sedang mengautentikasi request. Untuk token auth, kirim:

```http
Authorization: Token <token>
```

Sukses: `204 No Content` tanpa body. Endpoint ini juga menerima session authentication sesuai konfigurasi global; pada request session tanpa objek token, view tetap mengembalikan `204`.

## Project

### Bentuk data project

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "title": "Aplikasi Portofolio",
  "description": "Deskripsi project",
  "tech_stack": "Flutter, Django",
  "project_url": "https://example.com/project",
  "project_image_url": "https://example.com/image.png",
  "star_count": 2,
  "is_starred": false,
  "starred_by_names": "alice, bob"
}
```

`id`, `star_count`, `is_starred`, dan `starred_by_names` adalah nilai server/read-only. `project_url` dan `project_image_url` dapat berupa string kosong. Username pada `starred_by_names` saat ini dikirimkan oleh backend, termasuk pada response publik; jangan menganggap identitas pemberi star disembunyikan.

### `GET /api/v1/projects/`

Mengambil daftar project publik. Query opsional: `title` untuk pencarian substring tanpa membedakan kapitalisasi. Response `200 OK` berupa array objek project, termasuk `[]` jika kosong.

### `POST /api/v1/projects/`

Membuat project. Hanya superuser yang diizinkan oleh permission, dan view hanya menerima session authentication (termasuk perlindungan CSRF).

Request berisi field yang dapat ditulis:

```json
{
  "title": "Aplikasi Portofolio",
  "description": "Deskripsi project",
  "tech_stack": "Flutter, Django",
  "project_url": "https://example.com/project",
  "project_image_url": "https://example.com/image.png"
}
```

`project_url` dan `project_image_url` boleh kosong. Sukses `201 Created`, body berupa objek project lengkap.

### `GET /api/v1/projects/<project_id>/`

Mengambil satu project berdasarkan UUID. Publik. Sukses `200 OK` dengan objek project; ID yang tidak ditemukan menghasilkan `404 Not Found`.

### `PUT /api/v1/projects/<project_id>/`

Mengganti semua field input project. Hanya superuser atau anggota grup `Editor`; perlu session auth dan CSRF. Kirim field yang dapat ditulis seperti pada create. Sukses `200 OK` dengan objek project terbaru.

### `PATCH /api/v1/projects/<project_id>/`

Memperbarui sebagian field project. Hak akses dan autentikasi sama dengan `PUT`. Sukses `200 OK` dengan objek project terbaru.

### `DELETE /api/v1/projects/<project_id>/`

Menghapus project. Hanya superuser dengan session auth dan CSRF. Sukses `204 No Content`, tanpa body.

### `POST /api/v1/projects/<project_id>/star/`

Memerlukan pengguna terautentikasi melalui session (serta CSRF). Tidak perlu body: setiap request men-toggle status star pengguna saat ini. Sukses `200 OK` dengan objek project lengkap dan nilai star yang telah diperbarui.

## Blog post

### Bentuk data blog post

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

`id`, `created_at`, `star_count`, dan `is_starred` read-only. `picture_link` boleh kosong/null. Kategori yang tersedia: `ai`, `dsa`, `web-development`, `career`, `personal` (default model: `ai`).

### `GET /api/v1/blog-posts/`

Mengambil daftar blog post publik sebagai array JSON. Query opsional `title` melakukan pencarian substring tanpa membedakan kapitalisasi. Meskipun model blog memiliki urutan default berdasarkan tanggal terbaru, view API secara eksplisit mengurutkan hasil berdasarkan `title`, lalu `id`.

### `POST /api/v1/blog-posts/`

Membuat blog post. Hanya superuser; session auth dan CSRF diperlukan.

Request:

```json
{
  "title": "Judul tulisan",
  "content": "Isi tulisan",
  "category": "web-development",
  "picture_link": "https://example.com/blog.png"
}
```

Sukses `201 Created`, body berupa objek blog post lengkap. `title` dan `content` wajib tidak kosong setelah tag HTML dihapus dan whitespace dipangkas. Tag HTML juga dihapus dari nilai title/content yang diterima.

### `GET /api/v1/blog-posts/<blogpost_id>/`

Mengambil satu blog post berdasarkan integer ID. Publik; sukses `200 OK` dengan objek blog post, atau `404 Not Found` jika tidak ada.

### `PUT /api/v1/blog-posts/<blogpost_id>/`

Mengganti semua field input blog post. Hanya superuser atau anggota grup `Editor`, dengan session auth dan CSRF. Sukses `200 OK` dengan objek terbaru. Sertakan field input (`title`, `content`, `category`, `picture_link`) yang ingin dipertahankan.

### `PATCH /api/v1/blog-posts/<blogpost_id>/`

Memperbarui sebagian field blog post. Hak akses sama dengan `PUT`; sukses `200 OK` dengan objek terbaru.

### `DELETE /api/v1/blog-posts/<blogpost_id>/`

Menghapus blog post. Hanya superuser dengan session auth dan CSRF. Sukses `204 No Content`, tanpa body.

### `POST /api/v1/blog-post/<blogpost_id>/star/`

Memerlukan pengguna terautentikasi melalui session dan CSRF. Perhatikan path aktual memakai **`blog-post/` tunggal**, berbeda dari path koleksi/detail `blog-posts/`. Request tanpa body men-toggle star pengguna saat ini. Sukses `200 OK` dengan objek blog post yang diperbarui.

## Validasi dan error umum

- Field URL harus memenuhi validasi URL Django; field opsional dapat dikirim sebagai string kosong (blog `picture_link` juga dapat bernilai null).
- Project `title` wajib tidak kosong setelah tag HTML dihapus dan whitespace dipangkas. Serializer menghapus tag HTML dari `description` dan `tech_stack`.
- Blog `title` dan `content` wajib tidak kosong setelah tag HTML dihapus dan whitespace dipangkas.
- Input tidak valid menghasilkan `400 Bad Request` dengan body JSON berisi pesan validasi per field (bentuk detail mengikuti DRF).
- Request tanpa autentikasi/izin yang memadai ditolak (umumnya `401` atau `403`, tergantung skema autentikasi dan konteks session/CSRF).
- Path/detail yang tidak ditemukan menghasilkan `404 Not Found`; method yang tidak didukung ditolak DRF (umumnya `405 Method Not Allowed`).
- Penghapusan sukses `204 No Content`; jangan mencoba decode body JSON pada response ini.

## Status integrasi aplikasi mobile

`lib/services/api_client.dart` saat ini memanggil:

| Fitur mobile | Endpoint | Status |
|---|---|---|
| Muat project | `GET /api/v1/projects/` | Sesuai kontrak; client mengharapkan array JSON langsung. |
| Buat project | `POST /api/v1/projects/` | Path dan field sesuai, tetapi client mengirim token sedangkan view hanya memakai session auth; request token tidak memenuhi autentikasi view. |
| Login token | `POST /api/v1/auth/token/` | Mengirim username/password JSON dan membaca field `token`. |
| Logout | `POST /api/v1/auth/logout/` | Mengirim `Authorization: Token …`; cocok dengan autentikasi global token. |

Client mobile belum memiliki pemanggilan blog, project detail/update/delete/star, blog star, atau pencarian `title`. Model `Project` mobile juga belum menyimpan field response `star_count`, `is_starred`, dan `starred_by_names`. Token di `AuthState` saat ini hanya disimpan dalam memori aplikasi.

Dokumen ini mencatat kontrak dan batasan yang ada; tidak menyatakan bahwa seluruh endpoint sudah terintegrasi atau bahwa token dapat dipakai untuk operasi yang hanya menerima session authentication.
