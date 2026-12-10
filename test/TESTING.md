# Testing TeamSync

environment test, masing-masing di folder sendiri. Semua test memakai pola
**Arrange → Act → Assert**.

```
test/
├─ unit/                        # ENV 1: logika murni (tanpa DB & UI)
│  ├─ report_form_viewmodel_test.dart
│  └─ models_and_core_test.dart

└─ widget/                      # ENV 2: komponen UI dirender & diketuk
   ├─ common_widgets_test.dart
   └─ report_card_test.dart
```

## Menjalankan

```bash
flutter pub get
flutter test                    # semua environment
flutter test test/unit          # environment 1 saja
flutter test test/widget        # environment 2 saja

```

## Menambah test baru

```dart
test('deskripsi perilaku yang diharapkan', () async {
  // Arrange — siapkan data/objek
  // Act     — panggil fungsi yang diuji
  // Assert  — cek hasil dengan expect(...)
});
```
