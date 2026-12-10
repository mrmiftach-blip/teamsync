// ENVIRONMENT 2 — DATABASE TEST (alur ViewModel + SQLite)
// Menguji alur nyata pengguna: login, kirim laporan, ubah status kendala.
// ViewModel memakai repository asli dengan database di memori.

import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/data/models.dart';
import 'package:teamsync/viewmodels/auth_viewmodel.dart';
import 'package:teamsync/viewmodels/kendala_viewmodel.dart';
import 'package:teamsync/viewmodels/notification_viewmodel.dart';
import 'package:teamsync/viewmodels/report_viewmodel.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDb t;

  setUpAll(initTestDatabase);
  setUp(() async => t = await TestDb.open());
  tearDown(() async => t.close());

  group('AuthViewModel', () {
    test('pilih peran Manajer lalu Masuk → login berhasil', () async {
      // Arrange
      final vm = AuthViewModel(t.repo);
      await vm.selectRole(UserRole.manajer);

      // Act
      final ok = await vm.login();

      // Assert
      expect(ok, isTrue);
      expect(vm.currentUser?.name, 'Budi Santoso');
      expect(vm.currentUser?.role, UserRole.manajer);
      expect(vm.error, isNull);
      expect(vm.isLoading, isFalse);
    });

    test('password salah → gagal dengan pesan yang jelas', () async {
      // Arrange
      final vm = AuthViewModel(t.repo)..setPassword('salah123');

      // Act
      final ok = await vm.login();

      // Assert
      expect(ok, isFalse);
      expect(vm.currentUser, isNull);
      expect(vm.error, 'Email atau password salah.');
    });

    test('format email salah → ditolak sebelum cek database', () async {
      // Arrange
      final vm = AuthViewModel(t.repo)..setEmail('bukan-email');

      // Act
      final ok = await vm.login();

      // Assert
      expect(ok, isFalse);
      expect(vm.error, 'Format email belum benar.');
    });
  });

  group('ReportViewModel', () {
    late NotificationViewModel notif;
    late ReportViewModel reports;

    setUp(() async {
      notif = NotificationViewModel(t.repo);
      reports = ReportViewModel(t.repo, notif);
      await notif.load();
      await reports.load();
    });

    Future<String> kirim({required bool asDraft}) => reports.save(
          title: 'Kepuasan pelanggan',
          deptId: 'SAL-01',
          pic: 'Raka Putra',
          priority: Priority.sedang,
          category: 'Kinerja penjualan',
          indicator: 'Skor kepuasan',
          target: 90,
          realisasi: 92,
          notes: 'Survei Desember',
          asDraft: asDraft,
          authorName: 'Raka Putra',
          authorRole: 'Manajer',
        );

    test('kirim laporan → status Dalam review, tersimpan & ada notifikasi',
        () async {
      // Arrange
      final unreadBefore = notif.unreadCount;

      // Act
      final id = await kirim(asDraft: false);
      final inDb = (await t.repo.reports()).firstWhere((r) => r.id == id);

      // Assert
      expect(id, 'LAP-025'); // nomor terbesar seed LAP-024 + 1
      expect(inDb.status, ReportStatus.review);
      expect(inDb.comments.single.text, 'Survei Desember');
      expect(notif.unreadCount, unreadBefore + 1);
    });

    test('simpan draft → status Draft & tanpa notifikasi', () async {
      // Arrange
      final unreadBefore = notif.unreadCount;

      // Act
      final id = await kirim(asDraft: true);

      // Assert
      expect(reports.byId(id)?.status, ReportStatus.draft);
      expect(notif.unreadCount, unreadBefore);
    });

    test('filter status hanya menampilkan laporan yang cocok', () async {
      // Arrange
      reports.setScope({}); // tanpa batas lingkup (semua departemen)

      // Act
      reports.setStatusFilter(ReportStatus.selesai);

      // Assert
      expect(reports.filtered, isNotEmpty);
      expect(reports.filtered.every((r) => r.status == ReportStatus.selesai),
          isTrue);
    });
  });

  group('KendalaViewModel', () {
    test('moveTo memindah tahap, tersimpan di database & kirim notifikasi',
        () async {
      // Arrange
      final notif = NotificationViewModel(t.repo);
      final vm = KendalaViewModel(t.repo, notif);
      await notif.load();
      await vm.load();
      final unreadBefore = notif.unreadCount;

      // Act
      await vm.moveTo('K-03', KendalaStage.selesai, 'Budi Santoso');
      final inDb = (await t.repo.kendala()).firstWhere((k) => k.id == 'K-03');

      // Assert
      expect(vm.byStage(KendalaStage.selesai).map((k) => k.id),
          contains('K-03'));
      expect(inDb.stage, KendalaStage.selesai);
      expect(inDb.history, hasLength(1));
      expect(notif.unreadCount, unreadBefore + 1);
    });
  });
}
