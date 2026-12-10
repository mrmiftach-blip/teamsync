import 'models.dart';

/// Data awal (seed) yang diisikan ke database SQLite saat instalasi pertama
/// dan saat "Reset data contoh". Juga menyimpan daftar kategori.
class DummyRepository {
  static const demoPassword = 'teamsync';

  static AppUser userFor(UserRole role) => switch (role) {
        UserRole.pimpinan => const AppUser(
            name: 'Ana Putri',
            email: 'ana.putri@perusahaan.com',
            role: UserRole.pimpinan,
            scopeDeptIds: {'OPS-01', 'SAL-01', 'FIN-01', 'TEC-01'},
          ),
        UserRole.manajer => const AppUser(
            name: 'Budi Santoso',
            email: 'budi.santoso@perusahaan.com',
            role: UserRole.manajer,
            scopeDeptIds: {'OPS-01'},
          ),
        UserRole.staf => const AppUser(
            name: 'Sari Wijaya',
            email: 'sari.wijaya@perusahaan.com',
            role: UserRole.staf,
            scopeDeptIds: {'OPS-01'},
          ),
      };

  static const categories = [
    'Kinerja operasional',
    'Kinerja penjualan',
    'Keuangan',
    'Teknologi & sistem',
    'SDM',
  ];

  static const people = [
    'Sari Wijaya',
    'Budi Santoso',
    'Raka Putra',
    'Dina Laras',
    'Andi Pratama',
    'Ana Putri',
  ];

  static List<Department> departments() => const [
        Department(
          id: 'ORG-01',
          name: 'Organisasi TeamSync',
          level: UnitLevel.organisasi,
          center: '-',
          head: 'Ana Putri',
          headRole: 'Pimpinan',
        ),
        Department(
          id: 'OPS-01',
          name: 'Operasional',
          level: UnitLevel.departemen,
          parentId: 'ORG-01',
          center: 'Cost Center',
          head: 'Budi Santoso',
          headRole: 'Manajer',
          summaryStatus: 'Perlu tindak lanjut',
        ),
        Department(
          id: 'OPS-01-S1',
          name: 'Distribusi',
          level: UnitLevel.subDepartemen,
          parentId: 'OPS-01',
          center: 'Cost Center',
          head: 'Sari Wijaya',
          headRole: 'Staf',
        ),
        Department(
          id: 'OPS-01-T1',
          name: 'Tim SLA',
          level: UnitLevel.tim,
          parentId: 'OPS-01-S1',
          center: 'Cost Center',
          head: 'Sari Wijaya',
          headRole: 'Staf',
        ),
        Department(
          id: 'SAL-01',
          name: 'Penjualan',
          level: UnitLevel.departemen,
          parentId: 'ORG-01',
          center: 'Profit Center',
          head: 'Raka Putra',
          headRole: 'Manajer',
          summaryStatus: 'Sesuai target',
        ),
        Department(
          id: 'FIN-01',
          name: 'Keuangan',
          level: UnitLevel.departemen,
          parentId: 'ORG-01',
          center: 'Cost Center',
          head: 'Dina Laras',
          headRole: 'Manajer',
          summaryStatus: 'Dalam review',
        ),
        Department(
          id: 'TEC-01',
          name: 'Teknologi',
          level: UnitLevel.departemen,
          parentId: 'ORG-01',
          center: 'Cost Center',
          head: 'Andi Pratama',
          headRole: 'Manajer',
          summaryStatus: 'Sesuai target',
        ),
      ];

  static List<Report> reports() => [
        Report(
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
          notes:
              'Realisasi 88% dari target 95%. Armada terlambat pada dua rute.',
          updated: DateTime(2026, 11, 22, 10, 5),
          relatedKendalaId: 'K-03',
          comments: [
            Comment(
              author: 'Sari Wijaya',
              role: 'Staf',
              time: DateTime(2026, 11, 21, 9, 10),
              text:
                  'Realisasi 88% dari target 95%. Armada terlambat pada dua rute.',
            ),
            Comment(
              author: 'Budi Santoso',
              role: 'Manajer',
              time: DateTime(2026, 11, 21, 16, 30),
              text:
                  'Mohon koordinasi dengan tim distribusi. Catat rencana perbaikannya.',
            ),
            Comment(
              author: 'Sari Wijaya',
              role: 'Staf',
              time: DateTime(2026, 11, 22, 10, 5),
              text:
                  'Koordinasi sudah dilakukan. Jadwal armada pengganti sedang dikonfirmasi.',
              isFollowUp: true,
            ),
          ],
        ),
        Report(
          id: 'LAP-023',
          title: 'Capaian penjualan',
          deptId: 'SAL-01',
          pic: 'Raka Putra',
          status: ReportStatus.selesai,
          priority: Priority.sedang,
          category: 'Kinerja penjualan',
          indicator: 'Capaian penjualan',
          target: 100,
          realisasi: 104,
          notes: 'Target bulanan tercapai berkat program bundling.',
          updated: DateTime(2026, 11, 23, 8, 45),
        ),
        Report(
          id: 'LAP-022',
          title: 'Rekonsiliasi bulanan',
          deptId: 'FIN-01',
          pic: 'Dina Laras',
          status: ReportStatus.tindakLanjut,
          priority: Priority.sedang,
          category: 'Keuangan',
          indicator: 'Akurasi rekonsiliasi',
          target: 100,
          realisasi: 97,
          notes: 'Masih ada selisih pada tiga transaksi antar-rekening.',
          updated: DateTime(2026, 11, 20, 14, 0),
        ),
        Report(
          id: 'LAP-021',
          title: 'Ketersediaan sistem',
          deptId: 'TEC-01',
          pic: 'Andi Pratama',
          status: ReportStatus.review,
          priority: Priority.rendah,
          category: 'Teknologi & sistem',
          indicator: 'Uptime sistem',
          target: 99.5,
          realisasi: 99.7,
          notes: 'Uptime stabil, satu kali maintenance terjadwal.',
          updated: DateTime(2026, 11, 19, 11, 20),
        ),
        Report(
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
          updated: DateTime(2026, 11, 18, 9, 0),
        ),
      ];

  static List<Kendala> kendala() => [
        Kendala(id: 'K-01', title: 'Selisih data stok', deptId: 'OPS-01', priority: Priority.sedang, pic: 'Budi Santoso', stage: KendalaStage.baru),
        Kendala(id: 'K-02', title: 'Dokumen belum lengkap', deptId: 'FIN-01', priority: Priority.rendah, pic: 'Dina Laras', stage: KendalaStage.baru),
        Kendala(id: 'K-04', title: 'Integrasi data tertunda', deptId: 'TEC-01', priority: Priority.tinggi, pic: 'Andi Pratama', stage: KendalaStage.diproses),
        Kendala(id: 'K-05', title: 'Validasi transaksi', deptId: 'FIN-01', priority: Priority.sedang, pic: 'Dina Laras', stage: KendalaStage.diproses),
        Kendala(id: 'K-06', title: 'Revisi proyeksi', deptId: 'SAL-01', priority: Priority.sedang, pic: 'Raka Putra', stage: KendalaStage.diproses),
        Kendala(id: 'K-03', title: 'Armada terlambat', deptId: 'OPS-01', priority: Priority.tinggi, pic: 'Sari Wijaya', stage: KendalaStage.menunggu, relatedReportId: 'LAP-024'),
        Kendala(id: 'K-07', title: 'Konfirmasi pelanggan', deptId: 'SAL-01', priority: Priority.sedang, pic: 'Raka Putra', stage: KendalaStage.menunggu),
        Kendala(id: 'K-08', title: 'Akses laporan pulih', deptId: 'TEC-01', priority: Priority.rendah, pic: 'Andi Pratama', stage: KendalaStage.selesai),
      ];

  static List<AppNotification> notifications() => [
        AppNotification(
          id: 'N-03',
          type: NotifType.laporan,
          title: 'Laporan baru dari Penjualan',
          subtitle: 'SAL-01 • Capaian penjualan • Raka Putra',
          time: DateTime(2026, 11, 23, 8, 45),
          reportId: 'LAP-023',
        ),
        AppNotification(
          id: 'N-02',
          type: NotifType.kendala,
          title: 'Kendala butuh tindak lanjut',
          subtitle: 'OPS-01 • Armada terlambat • Sari Wijaya',
          time: DateTime(2026, 11, 22, 15, 40),
        ),
        AppNotification(
          id: 'N-01',
          type: NotifType.komentar,
          title: 'Komentar baru',
          subtitle: 'OPS-01 • Sari Wijaya membalas thread Ketepatan pengiriman',
          time: DateTime(2026, 11, 22, 10, 5),
          reportId: 'LAP-024',
        ),
        AppNotification(
          id: 'N-00',
          type: NotifType.status,
          title: 'Status kendala diperbarui',
          subtitle: 'TEC-01 • Akses laporan pulih → Selesai',
          time: DateTime(2026, 11, 21, 13, 15),
          unread: false,
        ),
      ];
}
