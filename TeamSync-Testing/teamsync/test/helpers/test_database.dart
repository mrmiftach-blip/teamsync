// Helper bersama untuk test yang memakai database.
//
// Di HP, sqflite memakai SQLite bawaan Android/iOS. Saat `flutter test`
// kode berjalan di komputer (Windows/macOS/Linux), jadi kita pakai
// sqflite_common_ffi dan database IN-MEMORY: cepat, tidak meninggalkan
// file, dan setiap test mendapat database baru yang bersih.

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teamsync/data/database/app_database.dart';
import 'package:teamsync/data/repositories/teamsync_repository.dart';

/// Panggil SEKALI di `setUpAll` pada setiap file test database.
void initTestDatabase() {
  // Dibutuhkan agar seed bisa membaca assets/data/product_backlog.json.
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Buka database baru di memori, lengkap dengan skema & data awal (seed).
Future<AppDatabase> openTestDatabase() =>
    AppDatabase.open(path: inMemoryDatabasePath, singleInstance: false);

/// Pasangan database + repository siap pakai untuk satu test.
class TestDb {
  TestDb._(this.appDb, this.repo);

  final AppDatabase appDb;
  final TeamSyncRepository repo;

  static Future<TestDb> open() async {
    final appDb = await openTestDatabase();
    return TestDb._(appDb, TeamSyncRepository(appDb));
  }

  Future<void> close() => appDb.db.close();
}

/// Data awal yang diisi seed (lihat lib/data/dummy_repository.dart
/// dan assets/data/product_backlog.json). Ubah di sini jika seed berubah.
class Seed {
  static const users = 3;
  static const departments = 7;
  static const reports = 5;
  static const kendala = 8;
  static const notifications = 4;
  static const unreadNotifications = 3;
  static const backlogItems = 36;
  static const demoPassword = 'teamsync';
  static const pimpinanEmail = 'ana.putri@perusahaan.com';
  static const manajerEmail = 'budi.santoso@perusahaan.com';
}
