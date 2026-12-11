# TeamSync — MVP (Smartphone)

Aplikasi pelaporan & tindak lanjut tim lintas departemen.
Flutter · Material 3 · pola MVVM ringan (ChangeNotifier) · database lokal **SQLite** (`sqflite`).

## Cara menjalankan di VS Code

Butuh **Flutter 3.27 atau lebih baru** (`flutter --version`).

```bash
# 1. Buat kerangka platform (android/ios) di folder ini
cd teamsync
flutter create . --project-name teamsync --org com.bintanresorts --platforms=android,ios

# 2. Ambil dependensi
flutter pub get

# 3. Jalankan di emulator / HP Android
flutter run
```

Atau buka folder di VS Code → pilih device (pojok kanan bawah) → **F5**.

> `flutter create .` hanya menambahkan folder `android/`, `ios/`, dll.
> Isi `lib/` dan `pubspec.yaml` tidak akan ditimpa.

Ganti nama aplikasi di layar HP: buka `android/app/src/main/AndroidManifest.xml`
→ `android:label="TeamSync"`.

## Login (dibuat lebih mudah)

1. Ketuk salah satu peran: **Staf / Manajer / Pimpinan**
2. Email & password contoh terisi otomatis (password: `teamsync`)
3. Tekan **Masuk sebagai …**

Lingkup data menyesuaikan peran: Pimpinan melihat 4 departemen,
Manajer & Staf hanya Operasional (OPS-01).

## Struktur folder

```
lib/
├─ main.dart                 # entry point, kunci orientasi portrait
├─ app.dart                  # MaterialApp + inisialisasi ViewModel
├─ core/
│  ├─ app_scope.dart         # InheritedWidget penyedia ViewModel
│  ├─ routes.dart            # named routes
│  ├─ theme.dart             # warna & tema Material 3
│  ├─ formatters.dart        # format tanggal, inisial
│  └─ security.dart          # hash password SHA-256
├─ data/
│  ├─ models.dart            # entitas & enum (status, prioritas, peran)
│  ├─ dummy_repository.dart  # data awal (seed) untuk database
│  ├─ database/
│  │  └─ app_database.dart   # skema 10 tabel SQLite (v2), seed, migrasi, reset, mapper
│  └─ repositories/
│     └─ teamsync_repository.dart  # akses data (query/insert/update)
├─ viewmodels/               # logika & state (MVVM)
│  ├─ auth_viewmodel.dart
│  ├─ backlog_viewmodel.dart  # Product Backlog (Agile)
│  ├─ report_viewmodel.dart
│  ├─ report_form_viewmodel.dart
│  ├─ kendala_viewmodel.dart
│  ├─ notification_viewmodel.dart
│  ├─ org_viewmodel.dart
│  └─ shell_viewmodel.dart
├─ widgets/                  # komponen UI yang dipakai ulang
│  ├─ common.dart            # SoonText (teks kabur), MenuTile, StatusBadge, dll.
│  └─ report_card.dart
└─ views/
   ├─ login/                 # 01 Login
   ├─ shell/                 # bottom navigation 5 menu
   ├─ dashboard/             # 02 Beranda / dashboard
   ├─ struktur/              # 03 Struktur organisasi
   ├─ report/                # 04 Form · 05 Daftar · 06 Detail & komentar
   ├─ kendala/               # 07 Papan kendala (tab per tahap)
   ├─ notifikasi/            # 08 Notifikasi
   ├─ backlog/               # Product Backlog: sprint, user story, item, status
   ├─ lainnya/               # profil, menu tambahan, keluar
   └─ coming_soon/           # tujuan semua menu "Segera"
```

## Cakupan MVP

| Fitur | Status |
|---|---|
| Login berbasis peran (1 ketukan) | ✅ |
| Dashboard: statistik, prioritas hari ini, ringkasan departemen | ✅ |
| Struktur organisasi bertingkat + validasi Department ID | ✅ |
| Kirim laporan dengan 4 tag wajib, simpan draft | ✅ |
| Daftar laporan: cari + filter departemen/status/prioritas | ✅ |
| Detail laporan + thread komentar asinkron, tandai selesai | ✅ |
| Papan kendala: ubah status + riwayat + notifikasi | ✅ |
| Notifikasi: belum dibaca/semua, tandai dibaca, buka konteks | ✅ |
| Database lokal SQLite + reset data contoh | ✅ |
| Password ter-hash (SHA-256) + migrasi database v1 → v2 | ✅ |
| Product Backlog di aplikasi (Lainnya → Product Backlog), status bisa diubah | ✅ |
| Lupa password, SSO, filter tanggal, lampiran, analitik, ekspor, pengaturan, profil, bantuan, kelola struktur, tambah kendala | 🔒 Segera (teks kabur, tetap bisa diklik) |

## Diagram akar proyek

`docs/diagram/diagram_akar.mmd` (sumber Mermaid, bisa diedit) · `diagram_akar.md` (preview di VS Code: Ctrl+Shift+V,
perlu ekstensi *Markdown Preview Mermaid Support*) · `diagram_akar.png` / `.svg` (gambar).

## Database

Data disimpan di `teamsync.db` (SQLite) di perangkat dan tetap ada setelah aplikasi ditutup.
Skema & relasi tabel: lihat [`docs/DATABASE.md`](docs/DATABASE.md).
Kembalikan ke data awal: **Lainnya → Reset data contoh**.

> sqflite berjalan di Android & iOS. Untuk Web/desktop perlu package tambahan.

## Product Backlog (Agile – Scrum)

- **Di aplikasi:** Lainnya → *Product Backlog* (filter sprint & status, ketuk item untuk ubah status).
- **Sheet:** *Product Backlog TeamSync* (36 item, 12 user story, Sprint 1–5).
- **Dokumen:** [`docs/PRODUCT_BACKLOG.md`](docs/PRODUCT_BACKLOG.md).

Sprint 1–3 (MVP) selesai. Sprint 4 sedang berjalan (hash password & layar backlog selesai,
riset backend sedang dikerjakan). Sprint 5: sinkronisasi, push notification, analitik, akun.
Menu bertuliskan kabur di aplikasi = item backlog yang belum dikerjakan.


Testing
file testing.md (di update tanggal 12 dec 2026)

push GitHub oleh miftach