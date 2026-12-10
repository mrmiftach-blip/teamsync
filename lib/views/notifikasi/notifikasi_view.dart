import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../viewmodels/shell_viewmodel.dart';
import '../../widgets/common.dart';

class NotifikasiView extends StatelessWidget {
  const NotifikasiView({super.key});

  void _open(BuildContext context, AppNotification n) {
    final s = AppScope.of(context);
    s.notif.markRead(n.id);
    if (n.reportId != null) {
      Navigator.pushNamed(context, Routes.reportDetail, arguments: n.reportId);
    } else {
      s.kendala.setDeptFilter(null);
      s.shell.go(ShellViewModel.kendala);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context).notif;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final items = vm.items;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifikasi'),
            actions: [
              TextButton(
                onPressed: vm.unreadCount == 0
                    ? null
                    : () {
                        vm.markAllRead();
                        showSnack(context, 'Semua notifikasi ditandai dibaca');
                      },
                child: const Text('Tandai semua dibaca'),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                          value: true,
                          label: Text('Belum dibaca (${vm.unreadCount})')),
                      const ButtonSegment(value: false, label: Text('Semua')),
                    ],
                    selected: {vm.unreadOnly},
                    onSelectionChanged: (v) => vm.setUnreadOnly(v.first),
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? ListView(children: [
                        EmptyState(
                          icon: Icons.notifications_off_outlined,
                          title: 'Semua sudah dibaca',
                          message: 'Tidak ada notifikasi baru saat ini.',
                          action: 'Lihat semua',
                          onAction: () => vm.setUnreadOnly(false),
                        ),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: items.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          if (i == items.length) return const _AsyncNote();
                          final n = items[i];
                          return _NotifCard(n: n, onTap: () => _open(context, n));
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.n, required this.onTap});

  final AppNotification n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final action = n.reportId != null
        ? (n.type == NotifType.komentar ? 'Baca & balas' : 'Buka laporan')
        : 'Lihat kendala';
    return Card(
      color: n.unread ? Colors.white : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(n.unread ? 26 : 10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(n.type.icon,
                    color: n.unread ? AppColors.primary : AppColors.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (n.unread) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                                color: AppColors.danger,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(n.title,
                              style: TextStyle(
                                  fontWeight: n.unread
                                      ? FontWeight.w800
                                      : FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(n.subtitle,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(fmtDateTime(n.time),
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                        const Spacer(),
                        Text('$action →',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AsyncNote extends StatelessWidget {
  const _AsyncNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule, color: AppColors.primary, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tidak perlu online bersamaan. Buka konteks, baca histori, lalu beri respons atau ubah status saat sempat.',
              style: TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
