# Database TeamSync (SQLite lokal)

File: `teamsync.db` (dibuat otomatis saat aplikasi pertama dibuka, lalu diisi data contoh).
Package: `sqflite` + `path`. Berjalan di **Android & iOS**.

## Relasi tabel

```
users (email PK)

departments (id PK) ──┐ parent_id → departments.id (hierarki 4 tingkat)
      │               │
      ├──< reports (id PK, dept_id FK)
      │        └──< comments (id PK, report_id FK, ON DELETE CASCADE)
      │
      └──< kendala (id PK, dept_id FK)
               └──< kendala_history (id PK, kendala_id FK, ON DELETE CASCADE)

notifications (id PK, report_id → laporan yang dibuka saat notifikasi diketuk)

sprints (no PK) ──< backlog_items (id PK, sprint FK, story_id FK) >── user_stories (id PK)
```

## Tabel & kolom

| Tabel | Kolom utama | Keterangan |
|---|---|---|
| `users` | email, name, role, password, scope | Peran: staf/manajer/pimpinan. `scope` = Department ID dipisah koma |
| `departments` | id, name, level, parent_id, center, head, head_role, summary_status, valid | Organisasi → Departemen → Sub-Departemen → Tim |
| `reports` | id, title, dept_id, pic, status, priority, category, indicator, target, realisasi, notes, updated_at, related_kendala_id | 4 tag wajib: dept_id, category, priority, pic |
| `comments` | id, report_id, author, role, created_at, text, is_followup | Thread komentar asinkron |
| `kendala` | id, title, dept_id, priority, pic, stage, related_report_id | stage: baru/diproses/menunggu/selesai |
| `kendala_history` | id, kendala_id, entry, created_at | Riwayat perubahan status |
| `notifications` | id, type, title, subtitle, created_at, unread, report_id | type: laporan/kendala/komentar/status |
| `sprints` | no, name, goal, dates | Sprint Scrum 2 minggu |
| `user_stories` | id, story | "Sebagai …, saya ingin …, sehingga …" |
| `backlog_items` | id, story_id, item, type, size, priority, sprint, estimate, status, sort_order | Product Backlog; estimate = hari; status: todo/inProgress/done |

Password di tabel `users` disimpan sebagai **hash SHA-256** (`lib/core/security.dart`), bukan teks biasa.

Waktu disimpan sebagai epoch milidetik (INTEGER). Enum disimpan sebagai nama (TEXT).

## Alur data (MVVM)

```
View  →  ViewModel  →  TeamSyncRepository  →  AppDatabase (SQLite)
```
- Saat start: `AppDependencies.create()` membuka DB dan memuat semua ViewModel.
- Setiap aksi (kirim laporan, balas komentar, ubah status kendala, tandai dibaca)
  langsung ditulis ke DB, jadi data tetap ada setelah aplikasi ditutup.
- **Lainnya → Reset data contoh** mengosongkan tabel dan mengisi ulang data awal.

## Catatan MVP
- Versi skema 2. Pengguna yang sudah memasang versi 1 otomatis dimigrasi
  (`onUpgrade`): tabel backlog ditambahkan dan password lama di-hash.
- Data awal backlog dibaca dari `assets/data/product_backlog.json`.
- Database hanya di perangkat. Backend API & sinkronisasi ada di backlog Sprint 4–5.
- Untuk melihat isi DB saat debug: Android Studio → App Inspection → Database Inspector.
