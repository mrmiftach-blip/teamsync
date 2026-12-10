// ENVIRONMENT 3 — WIDGET TEST
// Kartu laporan di Daftar laporan: isi yang tampil & aksi ketuk.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/core/theme.dart';
import 'package:teamsync/data/models.dart';
import 'package:teamsync/widgets/report_card.dart';

Report sampleReport() => Report(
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
      updated: DateTime(2026, 11, 22, 10, 5),
    );

Widget host(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
    );

void main() {
  testWidgets('menampilkan judul, status, PIC, prioritas & selisih target',
      (tester) async {
    // Arrange
    final report = sampleReport();

    // Act
    await tester.pumpWidget(host(ReportCard(
      report: report,
      deptName: 'Operasional',
      onTap: () {},
    )));

    // Assert
    expect(find.text('Ketepatan pengiriman'), findsOneWidget);
    expect(find.text('Dalam review'), findsOneWidget);
    expect(find.text('Sari Wijaya'), findsOneWidget);
    expect(find.text('Tinggi'), findsOneWidget);
    expect(find.text('Realisasi 88% / target 95%'), findsOneWidget);
    expect(find.text('(-7)'), findsOneWidget);
    expect(find.text('22 Nov 2026'), findsOneWidget);
  });

  testWidgets('mengetuk kartu memanggil onTap', (tester) async {
    // Arrange
    var opened = false;
    await tester.pumpWidget(host(ReportCard(
      report: sampleReport(),
      deptName: 'Operasional',
      onTap: () => opened = true,
    )));

    // Act
    await tester.tap(find.byType(ReportCard));
    await tester.pump();

    // Assert
    expect(opened, isTrue);
  });

  testWidgets('selisih positif ditampilkan dengan tanda +', (tester) async {
    // Arrange
    final report = sampleReport()
      ..realisasi = 104
      ..target = 100;

    // Act
    await tester.pumpWidget(host(ReportCard(
      report: report,
      deptName: 'Operasional',
      onTap: () {},
    )));

    // Assert
    expect(find.text('(+4)'), findsOneWidget);
  });
}
