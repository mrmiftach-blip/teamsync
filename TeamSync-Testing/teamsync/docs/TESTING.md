# Testing TeamSync

Tiga environment test, masing-masing di folder sendiri. Semua test memakai pola
**Arrange → Act → Assert**.

```
test/
├─ helpers/
│  └─ test_database.dart        # buka SQLite in-memory + angka data seed
├─ unit/                        # ENV 1: logika murni (tanpa DB & UI)
│  ├─ report_form_viewmodel_test.dart
│  └─ models_and_core_test.dart
├─ database/                    # ENV 2: SQLite sungguhan di memori
│  ├─ repository_test.dart
│  └─ viewmodel_flow_test.dart
└─ widget/                      # ENV 3: komponen UI dirender & diketuk
   ├─ common_widgets_test.dart
   └─ report_card_test.dart
```

| Environment | Yang diuji | Butuh | Kecepatan |
|---|---|---|---|
| unit | ViewModel form, model, formatter, hash password | — | paling cepat |
| database | Repository + ViewModel terhadap SQLite (login, simpan laporan, kendala, notifikasi, backlog) | `sqflite_common_ffi` | sedang |
| widget | StatusBadge, MenuTile (menu kabur "Segera"), EmptyState, ReportCard, navigasi ke halaman Segera hadir | — | sedang |

## Perubahan yang dibutuhkan (sudah diterapkan)

1. `pubspec.yaml` → `dev_dependencies`: tambah `sqflite_common_ffi: ^2.3.4`
2. `lib/data/database/app_database.dart` → `open()` menerima `path` & `singleInstance`
   (aplikasi tetap memanggil `AppDatabase.open()` tanpa argumen).
3. `test/widget_test.dart` lama dihapus; isinya pindah ke `test/unit/`.

## Menjalankan

```bash
flutter pub get
flutter test                    # semua environment
flutter test test/unit          # environment 1 saja
flutter test test/database      # environment 2 saja
flutter test test/widget        # environment 3 saja
flutter test --coverage         # + laporan coverage di coverage/lcov.info
```

Di VS Code: buka tab **Testing** (ikon tabung) → jalankan per folder/per test,
atau klik **Run | Debug** di atas setiap `test(...)`.

## Jika data seed diubah

Angka yang diharapkan (jumlah laporan, kendala, notifikasi, dll.) ada di satu
tempat: kelas `Seed` di `test/helpers/test_database.dart`. Perbarui di sana.

## Menambah test baru

```dart
test('deskripsi perilaku yang diharapkan', () async {
  // Arrange — siapkan data/objek
  // Act     — panggil fungsi yang diuji
  // Assert  — cek hasil dengan expect(...)
});
```
- Logika tanpa DB → `test/unit/`
- Butuh database → `test/database/` (pakai `setUpAll(initTestDatabase)` dan `TestDb.open()`)
- Komponen UI → `test/widget/` (pakai `testWidgets` + `tester.pumpWidget`)
