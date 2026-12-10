// ENVIRONMENT 3 — WIDGET TEST
// Komponen UI dirender di lingkungan test (tanpa HP/emulator), lalu
// diperiksa apa yang tampil dan apa yang terjadi saat diketuk.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/core/routes.dart';
import 'package:teamsync/core/theme.dart';
import 'package:teamsync/views/coming_soon/coming_soon_view.dart';
import 'package:teamsync/widgets/common.dart';

/// Bungkus widget dengan MaterialApp + route aplikasi agar navigasi jalan.
Widget host(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      onGenerateRoute: Routes.onGenerate,
      home: Scaffold(body: child),
    );

void main() {
  group('StatusBadge', () {
    testWidgets('menampilkan label status', (tester) async {
      // Arrange
      const badge = StatusBadge('Dalam review', AppColors.info);

      // Act
      await tester.pumpWidget(host(badge));

      // Assert
      expect(find.text('Dalam review'), findsOneWidget);
    });
  });

  group('MenuTile', () {
    testWidgets('menu aktif memanggil onTap saat diketuk', (tester) async {
      // Arrange
      var tapped = 0;
      await tester.pumpWidget(host(MenuTile(
        icon: Icons.account_tree_outlined,
        title: 'Struktur organisasi',
        onTap: () => tapped++,
      )));

      // Act
      await tester.tap(find.text('Struktur organisasi'));
      await tester.pump();

      // Assert
      expect(tapped, 1);
      expect(find.byType(SoonChip), findsNothing);
    });

    testWidgets('menu "segera" tampil kabur dengan label Segera',
        (tester) async {
      // Arrange
      const tile = MenuTile(
        icon: Icons.settings_outlined,
        title: 'Pengaturan',
        soon: true,
      );

      // Act
      await tester.pumpWidget(host(tile));

      // Assert
      expect(find.byType(SoonText), findsOneWidget);
      expect(find.byType(ImageFiltered), findsOneWidget); // efek kabur
      expect(find.text('Segera'), findsOneWidget);
    });

    testWidgets('menu "segera" tetap bisa diklik → halaman Segera hadir',
        (tester) async {
      // Arrange
      await tester.pumpWidget(host(const MenuTile(
        icon: Icons.lock_reset,
        title: 'Ubah password',
        soon: true,
      )));

      // Act
      await tester.tap(find.text('Ubah password'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(ComingSoonView), findsOneWidget);
      expect(find.text('Ubah password segera hadir'), findsOneWidget);
    });
  });

  group('EmptyState', () {
    testWidgets('tombol aksi memanggil callback', (tester) async {
      // Arrange
      var reset = false;
      await tester.pumpWidget(host(EmptyState(
        icon: Icons.search_off,
        title: 'Laporan tidak ditemukan',
        action: 'Reset filter',
        onAction: () => reset = true,
      )));

      // Act
      await tester.tap(find.text('Reset filter'));
      await tester.pump();

      // Assert
      expect(find.text('Laporan tidak ditemukan'), findsOneWidget);
      expect(reset, isTrue);
    });
  });
}
