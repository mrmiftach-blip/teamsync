# Product Backlog — TeamSync (Agile / Scrum)

Sumber yang sama dengan Sheet **Product Backlog TeamSync** dan file `assets/data/product_backlog.json`
(yang diisikan ke tabel `sprints`, `user_stories`, `backlog_items` saat database dibuat).

- Sprint: 2 minggu (time-boxed) · Estimasi: hari kerja · Size: Kecil / Sedang / Besar
- Status: Belum → Sedang dikerjakan → Selesai (Kanban: To Do → In Progress → Done)
- Urutan: prioritas & risiko tinggi di atas; item berprioritas tinggi dibuat lebih rinci

## Peran Scrum

| Peran | Tanggung jawab |
|---|---|
| Product Owner | Menyusun & mengurutkan backlog, menerima hasil sprint |
| Scrum Master | Menjaga Sprint Planning, Daily Scrum, Review, Retrospective berjalan |
| Tim Pengembang | Membangun item backlog di Flutter + SQLite |

## Sprint

| Sprint | Tujuan | Item | Hari | Selesai |
|---|---|---|---|---|
| 1 | Fondasi: login berbasis peran + database, dashboard, struktur organisasi | 9 | 20 | 9 |
| 2 | Pelaporan: kirim laporan bertag wajib, daftar & filter, komentar asinkron | 8 | 18 | 8 |
| 3 | Rilis MVP: papan kendala, notifikasi, unit test | 5 | 10 | 5 |
| 4 | Backend & kelengkapan: API, keamanan password, lampiran, tambah kendala | 8 | 27 | 2 |
| 5 | Sinkronisasi, push notification, analitik & ekspor, akun | 6 | 31 | 0 |

## Backlog

| ID | User Story | Item | Jenis | Size | Prioritas | Sprint | Perkiraan Waktu (hari) | Status |
|---|---|---|---|---|---|---|---|---|
| US001 | Sebagai pengguna (Staf/Manajer/Pimpinan), saya ingin masuk cukup dengan memilih peran, sehingga saya cepat mengakses workspace sesuai tanggung jawab saya. | Halaman login pilih peran 1 ketukan, akun contoh terisi otomatis | Fitur | Kecil | Tinggi | 1 | 2 | Selesai |
|  |  | Tabel users di database SQLite + validasi email/password | Fitur | Sedang | Tinggi | 1 | 3 | Selesai |
|  |  | Batasi data sesuai lingkup akses tiap peran | Fitur | Sedang | Tinggi | 1 | 3 | Selesai |
| US002 | Sebagai pimpinan, saya ingin melihat ringkasan laporan, kendala, dan tindak lanjut lintas departemen, sehingga saya cepat tahu unit mana yang perlu perhatian. | Kartu statistik laporan masuk, kendala terbuka, tindak lanjut pending | Fitur | Sedang | Tinggi | 1 | 3 | Selesai |
|  |  | Banner "Prioritas hari ini" dari selisih target terbesar | Fitur | Kecil | Sedang | 1 | 1 | Selesai |
|  |  | Ringkasan per departemen dengan tautan ke daftar laporan terfilter | Fitur | Sedang | Tinggi | 1 | 2 | Selesai |
| US003 | Sebagai pengguna, saya ingin menelusuri struktur organisasi bertingkat, sehingga Department ID yang saya pakai untuk tagging laporan pasti valid. | Tabel departments 4 tingkat (Organisasi, Departemen, Sub-Departemen, Tim) | Fitur | Sedang | Tinggi | 1 | 2 | Selesai |
|  |  | Tree buka/tutup dan detail unit terpilih | Fitur | Sedang | Sedang | 1 | 3 | Selesai |
|  |  | Tombol "Gunakan unit ini" meneruskan Department ID ke form laporan | Fitur | Kecil | Sedang | 1 | 1 | Selesai |
| US004 | Sebagai staf, saya ingin mengirim laporan kinerja dengan Department ID, kategori, prioritas, dan penanggung jawab, sehingga setiap laporan punya konteks dan pemilik tindak lanjut. | Form laporan dengan 4 tag wajib, progres tag, dan banner validasi | Fitur | Besar | Tinggi | 2 | 5 | Selesai |
|  |  | Simpan laporan ke tabel reports | Fitur | Sedang | Tinggi | 2 | 2 | Selesai |
|  |  | Simpan draft dan lanjutkan dari daftar laporan | Fitur | Sedang | Sedang | 2 | 2 | Selesai |
|  |  | Lampiran foto, PDF, atau Excel | Fitur | Sedang | Sedang | 4 | 4 | Belum |
| US005 | Sebagai manajer, saya ingin mencari dan memfilter laporan, sehingga saya cepat menemukan laporan yang perlu ditinjau. | Pencarian judul laporan / Department ID | Fitur | Kecil | Tinggi | 2 | 1 | Selesai |
|  |  | Filter departemen, status, dan prioritas | Fitur | Sedang | Tinggi | 2 | 2 | Selesai |
|  |  | Filter tanggal dan paginasi | Fitur | Kecil | Rendah | 4 | 2 | Belum |
| US006 | Sebagai anggota tim, saya ingin membaca dan membalas thread komentar laporan kapan saja, sehingga koordinasi berjalan tanpa harus rapat bersamaan. | Detail laporan dengan target, realisasi, dan selisih | Fitur | Sedang | Tinggi | 2 | 2 | Selesai |
|  |  | Thread komentar tersimpan di tabel comments | Fitur | Sedang | Tinggi | 2 | 3 | Selesai |
|  |  | Tandai selesai dan teruskan ke papan kendala | Fitur | Kecil | Sedang | 2 | 1 | Selesai |
| US007 | Sebagai manajer, saya ingin memperbarui status kendala dari ponsel, sehingga progres terpantau tanpa rapat. | Papan kendala 4 tahap dalam bentuk tab | Fitur | Sedang | Tinggi | 3 | 3 | Selesai |
|  |  | Ubah status + riwayat di tabel kendala_history | Fitur | Kecil | Sedang | 3 | 2 | Selesai |
|  |  | Tambah kendala baru dari laporan | Fitur | Sedang | Sedang | 4 | 3 | Belum |
| US008 | Sebagai penanggung jawab, saya ingin menerima notifikasi saat ada laporan, komentar, atau perubahan status, sehingga saya bisa menindaklanjuti saat sempat. | Daftar notifikasi belum dibaca/semua dan tandai dibaca | Fitur | Sedang | Tinggi | 3 | 2 | Selesai |
|  |  | Notifikasi otomatis saat laporan dikirim atau status berubah | Fitur | Sedang | Tinggi | 3 | 2 | Selesai |
|  |  | Push notification ke HP (Firebase Cloud Messaging) | Fitur | Besar | Sedang | 5 | 8 | Belum |
| US009 | Sebagai tim pengembang, kami ingin pengujian otomatis, sehingga setiap rilis tetap stabil. | Unit test ViewModel (mandatory tagging) | Perbaikan teknis | Kecil | Sedang | 3 | 1 | Selesai |
|  |  | Integration test database (sqflite_common_ffi) | Perbaikan teknis | Sedang | Sedang | 4 | 2 | Belum |
|  |  | Product Backlog tersimpan di database & tampil di aplikasi | Fitur | Kecil | Sedang | 4 | 2 | Selesai |
| US010 | Sebagai pimpinan, saya ingin data laporan tersinkron antar perangkat tim, sehingga semua orang melihat data yang sama. | Riset arsitektur backend dan API | Riset | Sedang | Tinggi | 4 | 3 | Sedang dikerjakan |
|  |  | Hash password di database | Perbaikan teknis | Kecil | Tinggi | 4 | 1 | Selesai |
|  |  | Backend REST API + autentikasi token | Fitur | Besar | Tinggi | 4 | 10 | Belum |
|  |  | Sinkronisasi SQLite dengan server (offline-first) | Perbaikan teknis | Besar | Tinggi | 5 | 8 | Belum |
| US011 | Sebagai pengguna, saya ingin memulihkan password dan mengatur profil, sehingga akun saya aman dan sesuai kebutuhan. | Lupa password dan SSO perusahaan | Fitur | Sedang | Sedang | 5 | 4 | Belum |
|  |  | Profil, pengaturan, dan ubah password | Fitur | Sedang | Rendah | 5 | 3 | Belum |
| US012 | Sebagai pimpinan, saya ingin melihat tren kinerja dan mengekspor laporan, sehingga mudah dipakai dalam rapat manajemen. | Grafik tren kinerja per departemen | Fitur | Besar | Sedang | 5 | 5 | Belum |
|  |  | Ekspor laporan ke PDF / Excel | Fitur | Sedang | Rendah | 5 | 3 | Belum |

## Ritme sprint

1. **Sprint Planning** — pilih item teratas backlog sesuai kapasitas 2 minggu.
2. **Daily Scrum** — 15 menit: kemarin, hari ini, hambatan.
3. **Sprint Review** — demo aplikasi ke pengguna (pimpinan/manajer/staf), catat masukan sebagai item baru.
4. **Sprint Retrospective** — apa yang dipertahankan & diperbaiki di sprint berikutnya.
5. Perbarui status di aplikasi (**Lainnya → Product Backlog**) dan di Sheet.
