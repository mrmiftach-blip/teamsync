// ENVIRONMENT 1 — UNIT TEST
// Logika murni: tanpa database, tanpa UI. Paling cepat dijalankan.
// Pola setiap test: Arrange → Act → Assert.

import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/data/models.dart';
import 'package:teamsync/viewmodels/report_form_viewmodel.dart';

void main() {
  group('ReportFormViewModel – mandatory tagging (US004)', () {
    test('pengiriman ditahan bila 4 tag wajib masih kosong', () {
      // Arrange
      final vm = ReportFormViewModel();

      // Act
      vm.set(() {
        vm.title = 'Ketepatan pengiriman';
        vm.target = '95';
        vm.realisasi = '88';
      });

      // Assert
      expect(vm.canSubmit, isFalse);
      expect(vm.missingTags, [
        'Department ID',
        'Kategori',
        'Prioritas',
        'Penanggung jawab',
      ]);
      expect(vm.completedTags, 0);
    });

    test('pengiriman aktif bila semua tag & angka terisi', () {
      // Arrange
      final vm = ReportFormViewModel(deptId: 'OPS-01');

      // Act
      vm.set(() {
        vm.title = 'Ketepatan pengiriman';
        vm.category = 'Kinerja operasional';
        vm.priority = Priority.tinggi;
        vm.pic = 'Sari Wijaya';
        vm.target = '95';
        vm.realisasi = '88';
      });

      // Assert
      expect(vm.missingTags, isEmpty);
      expect(vm.completedTags, 4);
      expect(vm.canSubmit, isTrue);
    });

    test('angka dengan koma desimal (format Indonesia) tetap terbaca', () {
      // Arrange
      final vm = ReportFormViewModel();

      // Act
      vm.set(() {
        vm.target = '99,5';
        vm.realisasi = '99,7';
      });

      // Assert
      expect(vm.targetValue, 99.5);
      expect(vm.realisasiValue, 99.7);
      expect(vm.numbersOk, isTrue);
    });

    test('teks bukan angka membuat numbersOk = false', () {
      // Arrange
      final vm = ReportFormViewModel();

      // Act
      vm.set(() {
        vm.target = 'sembilan puluh';
        vm.realisasi = '88';
      });

      // Assert
      expect(vm.targetValue, isNull);
      expect(vm.numbersOk, isFalse);
    });

    test('draft lama mengisi ulang semua isian form', () {
      // Arrange
      final draft = Report(
        id: 'LAP-020',
        title: 'Efisiensi distribusi',
        deptId: 'OPS-01',
        pic: 'Budi Santoso',
        status: ReportStatus.draft,
        priority: Priority.sedang,
        category: 'Kinerja operasional',
        indicator: 'Biaya per pengiriman',
        target: 100,
        realisasi: 96,
        notes: '',
        updated: DateTime(2026, 11, 18),
      );

      // Act
      final vm = ReportFormViewModel(draft: draft);

      // Assert
      expect(vm.editingId, 'LAP-020');
      expect(vm.deptId, 'OPS-01');
      expect(vm.priority, Priority.sedang);
      expect(vm.target, '100'); // 100.0 ditampilkan tanpa ".0"
      expect(vm.canSubmit, isTrue);
    });

    test('markTried memberi tahu listener (untuk menampilkan error)', () {
      // Arrange
      final vm = ReportFormViewModel();
      var notified = 0;
      vm.addListener(() => notified++);

      // Act
      vm.markTried();

      // Assert
      expect(vm.triedSubmit, isTrue);
      expect(notified, 1);
    });
  });
}
