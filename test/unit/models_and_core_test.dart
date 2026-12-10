// ENVIRONMENT 1 — UNIT TEST
// Model, enum, format tanggal, dan hash password. Tanpa database & UI.

import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/core/formatters.dart';
import 'package:teamsync/core/security.dart';
import 'package:teamsync/data/models.dart';

void main() {
  group('Report', () {
    test('gap = realisasi - target (negatif bila di bawah target)', () {
      // Arrange
      final report = Report(
        id: 'LAP-024',
        title: 'Ketepatan pengiriman',
        deptId: 'OPS-01',
        pic: 'Sari Wijaya',
        status: ReportStatus.review,
        priority: Priority.tinggi,
        category: 'Kinerja operasional',
        indicator: 'Ketepatan pengiriman',
        target: 95,
        realisasi: 88,
        notes: '',
        updated: DateTime(2026, 11, 22),
      );

      // Act
      final gap = report.gap;

      // Assert
      expect(gap, -7);
    });
  });

  group('Label & konversi enum', () {
    test('status backlog dikenali dari label Sheet maupun Kanban', () {
      // Arrange
      const labels = ['Selesai', 'Sedang dikerjakan', 'To Do', 'tidak dikenal'];

      // Act
      final result = labels.map(BacklogStatusX.fromLabel).toList();

      // Assert
      expect(result, [
        BacklogStatus.done,
        BacklogStatus.inProgress,
        BacklogStatus.todo,
        BacklogStatus.todo, // label asing → default "Belum"
      ]);
    });

    test('prioritas dari label, tidak peka huruf besar/kecil', () {
      // Arrange
      const input = ['Tinggi', 'rendah', 'SEDANG'];

      // Act
      final result = input.map(priorityFromLabel).toList();

      // Assert
      expect(result, [Priority.tinggi, Priority.rendah, Priority.sedang]);
    });

    test('label status laporan sesuai tampilan aplikasi', () {
      // Arrange
      const status = ReportStatus.tindakLanjut;

      // Act
      final label = status.label;

      // Assert
      expect(label, 'Tindak lanjut');
    });
  });

  group('Formatter', () {
    test('fmtDate memakai nama bulan Indonesia', () {
      // Arrange
      final date = DateTime(2026, 12, 14);

      // Act
      final text = fmtDate(date);

      // Assert
      expect(text, '14 Des 2026');
    });

    test('initials mengambil huruf depan dua kata pertama', () {
      // Arrange
      const names = ['Sari Wijaya', 'ana', '   '];

      // Act
      final result = names.map(initials).toList();

      // Assert
      expect(result, ['SW', 'A', '?']);
    });
  });

  group('Keamanan password', () {
    test('hashPassword konsisten, 64 karakter hex, bukan teks asli', () {
      // Arrange
      const plain = 'teamsync';

      // Act
      final hash1 = hashPassword(plain);
      final hash2 = hashPassword(plain);

      // Assert
      expect(hash1, hash2);
      expect(hash1, hasLength(64));
      expect(hash1, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(hash1, isNot(contains(plain)));
    });

    test('password berbeda menghasilkan hash berbeda', () {
      // Arrange
      const a = 'teamsync';
      const b = 'teamsync1';

      // Act & Assert
      expect(hashPassword(a), isNot(hashPassword(b)));
    });
  });
}
