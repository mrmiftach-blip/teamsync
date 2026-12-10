import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../viewmodels/shell_viewmodel.dart';
import '../dashboard/dashboard_view.dart';
import '../kendala/kendala_board_view.dart';
import '../lainnya/lainnya_view.dart';
import '../notifikasi/notifikasi_view.dart';
import '../report/report_list_view.dart';

/// Kerangka utama dengan bottom navigation (5 menu).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([scope.shell, scope.notif]),
      builder: (context, _) {
        final index = scope.shell.index;
        return PopScope(
          // Tombol back Android: kembali ke Beranda dulu sebelum keluar.
          canPop: index == ShellViewModel.beranda,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) scope.shell.go(ShellViewModel.beranda);
          },
          child: Scaffold(
            body: IndexedStack(
              index: index,
              children: const [
                DashboardView(),
                ReportListView(),
                KendalaBoardView(),
                NotifikasiView(),
                LainnyaView(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: scope.shell.go,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.space_dashboard_outlined),
                  selectedIcon: Icon(Icons.space_dashboard),
                  label: 'Beranda',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.description_outlined),
                  selectedIcon: Icon(Icons.description),
                  label: 'Laporan',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.view_kanban_outlined),
                  selectedIcon: Icon(Icons.view_kanban),
                  label: 'Kendala',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: scope.notif.unreadCount > 0,
                    label: Text('${scope.notif.unreadCount}'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                  selectedIcon: const Icon(Icons.notifications),
                  label: 'Notifikasi',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.menu),
                  selectedIcon: Icon(Icons.menu_open),
                  label: 'Lainnya',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
