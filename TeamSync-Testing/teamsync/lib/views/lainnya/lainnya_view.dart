import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../viewmodels/shell_viewmodel.dart';
import '../../widgets/common.dart';

class LainnyaView extends StatelessWidget {
  const LainnyaView({super.key});

  Future<void> _logout(BuildContext context) async {
    final s = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari TeamSync?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      s.auth.logout();
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    }
  }

  Future<void> _resetData(BuildContext context) async {
    final s = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset data contoh?'),
        content: const Text(
            'Semua laporan, komentar, kendala, dan notifikasi di perangkat ini '
            'akan dihapus dan diganti data contoh awal. Anda akan keluar.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
                minimumSize: const Size(100, 44),
                backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await s.repository.resetToSeed();
      await s.reloadAll();
    } catch (e) {
      if (context.mounted) showSnack(context, 'Reset gagal: $e');
      return;
    }
    if (!context.mounted) return;
    showSnack(context, 'Data contoh dipulihkan. Silakan masuk kembali.');
    s.auth.logout();
    Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final user = s.auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    Widget group(String title, List<Widget> tiles) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Text(title.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted)),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                for (int i = 0; i < tiles.length; i++) ...[
                  tiles[i],
                  if (i < tiles.length - 1)
                    const Divider(indent: 72, endIndent: 16),
                ],
              ]),
            ),
          ],
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // ---------------- Profil
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  UserAvatar(user.name, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        Text(user.email,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                        const SizedBox(height: 6),
                        StatusBadge(user.role.label, AppColors.primary,
                            dense: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lingkup akses: ${user.scopeDeptIds.join(', ')}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),

          group('Ruang kerja', [
            MenuTile(
              icon: Icons.account_tree_outlined,
              title: 'Struktur organisasi',
              subtitle: 'Hierarki unit & Department ID',
              onTap: () => Navigator.pushNamed(context, Routes.struktur),
            ),
            MenuTile(
              icon: Icons.post_add,
              title: 'Kirim laporan',
              subtitle: 'Laporan kinerja dengan tag wajib',
              onTap: () => Navigator.pushNamed(context, Routes.reportForm),
            ),
            MenuTile(
              icon: Icons.view_kanban_outlined,
              title: 'Papan kendala',
              subtitle: 'Pantau & ubah status kendala',
              onTap: () => s.shell.go(ShellViewModel.kendala),
            ),
            const MenuTile(
              icon: Icons.insights_outlined,
              title: 'Analitik & grafik',
              subtitle: 'Tren kinerja per departemen',
              soon: true,
            ),
            const MenuTile(
              icon: Icons.file_download_outlined,
              title: 'Ekspor laporan',
              subtitle: 'PDF / Excel',
              soon: true,
            ),
            const MenuTile(
              icon: Icons.calendar_month_outlined,
              title: 'Kalender tenggat',
              subtitle: 'Jadwal laporan periodik',
              soon: true,
            ),
          ]),

          group('Pengembangan (Agile)', [
            MenuTile(
              icon: Icons.view_list_outlined,
              title: 'Product Backlog',
              subtitle:
                  '${s.backlog.stories.length} user story • ${s.backlog.allItems.length} item • sprint ${s.backlog.activeSprint ?? '-'} berjalan',
              onTap: () => Navigator.pushNamed(context, Routes.backlog),
            ),
          ]),

          group('Akun', [
            const MenuTile(
              icon: Icons.person_outline,
              title: 'Profil & akun',
              soon: true,
            ),
            const MenuTile(
              icon: Icons.settings_outlined,
              title: 'Pengaturan',
              subtitle: 'Bahasa, tema, preferensi notifikasi',
              soon: true,
            ),
            const MenuTile(
              icon: Icons.lock_reset,
              title: 'Ubah password',
              soon: true,
            ),
          ]),

          group('Data', [
            MenuTile(
              icon: Icons.storage_outlined,
              title: 'Database lokal',
              subtitle: 'SQLite • tersimpan di perangkat ini',
              trailing: const StatusBadge('Aktif', AppColors.success, dense: true),
              onTap: () => showSnack(context,
                  'Data tersimpan di teamsync.db (10 tabel) dan tetap ada setelah aplikasi ditutup.'),
            ),
            MenuTile(
              icon: Icons.restart_alt,
              title: 'Reset data contoh',
              subtitle: 'Kembalikan database ke data awal',
              onTap: () => _resetData(context),
            ),
            const MenuTile(
              icon: Icons.cloud_sync_outlined,
              title: 'Sinkronisasi server',
              subtitle: 'Data bersama antar perangkat',
              soon: true,
            ),
          ]),

          group('Bantuan', [
            const MenuTile(
              icon: Icons.help_outline,
              title: 'Pusat bantuan',
              soon: true,
            ),
            MenuTile(
              icon: Icons.info_outline,
              title: 'Tentang aplikasi',
              subtitle: 'TeamSync v1.0.0 (MVP)',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'TeamSync',
                applicationVersion: '1.0.0 (MVP)',
                applicationLegalese:
                    'Pelaporan lintas departemen & kolaborasi asinkron.',
              ),
            ),
            MenuTile(
              icon: Icons.logout,
              title: 'Keluar',
              danger: true,
              trailing: const SizedBox.shrink(),
              onTap: () => _logout(context),
            ),
          ]),
        ],
      ),
    );
  }
}
