// ENVIRONMENT 2 — DATABASE TEST (integrasi SQLite)
// Repository diuji terhadap database SQLite sungguhan di memori.
// Setiap test membuka database baru (setUp) dan menutupnya (tearDown),
// jadi test tidak saling memengaruhi.

import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/core/security.dart';
import 'package:teamsync/data/models.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDb t;

  setUpAll(initTestDatabase);
  setUp(() async => t = await TestDb.open());
  tearDown(() async => t.close());

  group('Seed data awal', () {
    test('semua tabel terisi sesuai data contoh', () async {
      // Arrange: database baru sudah di-seed oleh setUp.

      // Act
      final departments = await t.repo.departments();
      final reports = await t.repo.reports();
      final kendala = await t.repo.kendala();
      final backlog = await t.repo.backlogItems();

      // Assert
      expect(departments, hasLength(Seed.departments));
      expect(reports, hasLength(Seed.reports));
      expect(kendala, hasLength(Seed.kendala));
      expect(backlog, hasLength(Seed.backlogItems));
    });

    test('password disimpan sebagai hash, bukan teks asli', () async {
      // Arrange
      final db = t.appDb.db;

      // Act
      final rows = await db.query('users',
          where: 'email = ?', whereArgs: [Seed.pimpinanEmail]);
      final stored = rows.single['password'] as String;

      // Assert
      expect(stored, isNot(Seed.demoPassword));
      expect(stored, hashPassword(Seed.demoPassword));
    });
  });

  group('Login', () {
    test('email & password benar → user dengan peran yang tepat', () async {
      // Arrange
      const email = Seed.pimpinanEmail;

      // Act
      final user = await t.repo.login(email, Seed.demoPassword);

      // Assert
      expect(user, isNotNull);
      expect(user!.role, UserRole.pimpinan);
      expect(user.scopeDeptIds, contains('OPS-01'));
    });

    test('email tidak peka huruf besar/kecil', () async {
      // Arrange
      final email = Seed.manajerEmail.toUpperCase();

      // Act
      final user = await t.repo.login(email, Seed.demoPassword);

      // Assert
      expect(user?.role, UserRole.manajer);
    });

    test('password salah → null', () async {
      // Arrange
      const wrongPassword = 'salah123';

      // Act
      final user = await t.repo.login(Seed.pimpinanEmail, wrongPassword);

      // Assert
      expect(user, isNull);
    });
  });

  group('Laporan & komentar', () {
    test('upsertReport menyimpan laporan baru', () async {
      // Arrange
      final report = Report(
        id: 'LAP-900',
        title: 'Uji simpan',
        deptId: 'TEC-01',
        pic: 'Andi Pratama',
        status: ReportStatus.review,
        priority: Priority.rendah,
        category: 'Teknologi & sistem',
        indicator: 'Uptime',
        target: 99,
        realisasi: 98,
        notes: 'Catatan uji',
        updated: DateTime(2026, 12, 14, 9),
      );

      // Act
      await t.repo.upsertReport(report);
      final all = await t.repo.reports();

      // Assert
      expect(all, hasLength(Seed.reports + 1));
      final saved = all.firstWhere((r) => r.id == 'LAP-900');
      expect(saved.title, 'Uji simpan');
      expect(saved.priority, Priority.rendah);
      expect(saved.realisasi, 98);
    });

    test('upsertReport dengan ID yang sama memperbarui, bukan menambah',
        () async {
      // Arrange
      final report = (await t.repo.reports()).firstWhere((r) => r.id == 'LAP-024');
      report.status = ReportStatus.selesai;

      // Act
      await t.repo.upsertReport(report);
      final all = await t.repo.reports();

      // Assert
      expect(all, hasLength(Seed.reports));
      expect(all.firstWhere((r) => r.id == 'LAP-024').status,
          ReportStatus.selesai);
    });

    test('addComment menambah komentar ke laporan', () async {
      // Arrange
      final before = (await t.repo.reports())
          .firstWhere((r) => r.id == 'LAP-024')
          .comments
          .length;
      final comment = Comment(
        author: 'Budi Santoso',
        role: 'Manajer',
        time: DateTime(2026, 12, 14, 10),
        text: 'Mohon update besok pagi.',
      );

      // Act
      await t.repo.addComment('LAP-024', comment);
      final after = (await t.repo.reports())
          .firstWhere((r) => r.id == 'LAP-024')
          .comments;

      // Assert
      expect(after, hasLength(before + 1));
      expect(after.last.text, 'Mohon update besok pagi.');
    });
  });

  group('Kendala, notifikasi & backlog', () {
    test('updateKendalaStage mengubah tahap & mencatat riwayat', () async {
      // Arrange
      const id = 'K-03'; // seed: tahap "menunggu"

      // Act
      await t.repo.updateKendalaStage(
          id, KendalaStage.selesai, 'Uji: Menunggu → Selesai');
      final k = (await t.repo.kendala()).firstWhere((k) => k.id == id);

      // Assert
      expect(k.stage, KendalaStage.selesai);
      expect(k.history, ['Uji: Menunggu → Selesai']);
    });

    test('markNotificationRead mengurangi jumlah belum dibaca', () async {
      // Arrange
      final unreadBefore =
          (await t.repo.notifications()).where((n) => n.unread).toList();

      // Act
      await t.repo.markNotificationRead(unreadBefore.first.id);
      final unreadAfter =
          (await t.repo.notifications()).where((n) => n.unread).length;

      // Assert
      expect(unreadBefore, hasLength(Seed.unreadNotifications));
      expect(unreadAfter, Seed.unreadNotifications - 1);
    });

    test('updateBacklogStatus tersimpan di database', () async {
      // Arrange
      final item = (await t.repo.backlogItems())
          .firstWhere((i) => i.status == BacklogStatus.todo);

      // Act
      await t.repo.updateBacklogStatus(item.id, BacklogStatus.inProgress);
      final updated =
          (await t.repo.backlogItems()).firstWhere((i) => i.id == item.id);

      // Assert
      expect(updated.status, BacklogStatus.inProgress);
    });

    test('resetToSeed mengembalikan data ke kondisi awal', () async {
      // Arrange: ubah data dulu.
      await t.repo.updateKendalaStage(
          'K-03', KendalaStage.selesai, 'diubah sebelum reset');
      await t.repo.markAllNotificationsRead();

      // Act
      await t.repo.resetToSeed();
      final k = (await t.repo.kendala()).firstWhere((k) => k.id == 'K-03');
      final unread =
          (await t.repo.notifications()).where((n) => n.unread).length;

      // Assert
      expect(k.stage, KendalaStage.menunggu);
      expect(k.history, isEmpty);
      expect(unread, Seed.unreadNotifications);
    });
  });
}
