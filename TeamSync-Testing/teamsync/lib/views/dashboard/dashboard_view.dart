import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../viewmodels/shell_viewmodel.dart';
import '../../widgets/common.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  // Tanggal acuan data contoh (sesuai prototipe).
  static final _today = DateTime(2026, 11, 23);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([s.reports, s.kendala, s.notif, s.auth]),
      builder: (context, _) {
        final user = s.auth.currentUser;
        if (user == null) return const SizedBox.shrink();
        final top = s.reports.topPriority;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab-dashboard',
            onPressed: () => Navigator.pushNamed(context, Routes.reportForm),
            icon: const Icon(Icons.add),
            label: const Text('Kirim laporan'),
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // ---------------- Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                    child: Row(
                      children: [
                        UserAvatar(user.name, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Halo, ${user.name.split(' ').first}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                              Text(
                                '${user.role.label} • ${fmtLongDate(_today)}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                        NotifBell(
                          count: s.notif.unreadCount,
                          onTap: () => s.shell.go(ShellViewModel.notifikasi),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        'Dashboard ${user.role.label.toLowerCase()}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ringkasan ${s.reports.scopedDepartments.length} unit dalam lingkup tanggung jawab Anda',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),

                      // ---------------- Kartu statistik
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: 'Laporan masuk',
                              value: '${s.reports.visible.length}',
                              caption: fmtMonthYear(_today),
                              icon: Icons.inbox_outlined,
                              color: AppColors.info,
                              onTap: () => s.shell.go(ShellViewModel.laporan),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              label: 'Kendala terbuka',
                              value: '${s.kendala.openCount}',
                              caption: 'Butuh koordinasi',
                              icon: Icons.report_problem_outlined,
                              color: AppColors.danger,
                              onTap: () => s.shell.go(ShellViewModel.kendala),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              label: 'Tindak lanjut',
                              value: '${s.reports.pendingFollowUp}',
                              caption: 'Pending',
                              icon: Icons.pending_actions_outlined,
                              color: AppColors.warning,
                              onTap: () {
                                s.reports.resetFilters();
                                s.reports.setStatusFilter(
                                    ReportStatus.tindakLanjut);
                                s.shell.go(ShellViewModel.laporan);
                              },
                            ),
                          ),
                        ],
                      ),

                      // ---------------- Prioritas hari ini
                      if (top != null) ...[
                        const SizedBox(height: 16),
                        _PriorityBanner(
                          text:
                              '${top.title} berada ${(top.gap.abs()).toStringAsFixed(0)} poin di bawah target.',
                          onTap: () => Navigator.pushNamed(
                              context, Routes.reportDetail,
                              arguments: top.id),
                        ),
                      ],

                      // ---------------- Aksi cepat
                      const SectionHeader('Aksi cepat'),
                      GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.82,
                        children: [
                          _QuickAction(
                            icon: Icons.post_add,
                            label: 'Kirim laporan',
                            onTap: () => Navigator.pushNamed(
                                context, Routes.reportForm),
                          ),
                          _QuickAction(
                            icon: Icons.account_tree_outlined,
                            label: 'Struktur organisasi',
                            onTap: () =>
                                Navigator.pushNamed(context, Routes.struktur),
                          ),
                          _QuickAction(
                            icon: Icons.insights_outlined,
                            label: 'Analitik',
                            soon: true,
                            onTap: () =>
                                Routes.openSoon(context, 'Analitik & grafik'),
                          ),
                          _QuickAction(
                            icon: Icons.file_download_outlined,
                            label: 'Ekspor',
                            soon: true,
                            onTap: () =>
                                Routes.openSoon(context, 'Ekspor laporan'),
                          ),
                        ],
                      ),

                      // ---------------- Ringkasan per departemen
                      SectionHeader(
                        'Ringkasan per departemen',
                        action: 'Semua',
                        onAction: () {
                          s.reports.resetFilters();
                          s.shell.go(ShellViewModel.laporan);
                        },
                      ),
                      Card(
                        child: Column(
                          children: [
                            for (final d in s.reports.scopedDepartments) ...[
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                title: Text(d.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(
                                  '${d.id} • ${d.center} • ${s.reports.countForDept(d.id)} laporan',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge(
                                      d.summaryStatus,
                                      _summaryColor(d.summaryStatus),
                                      dense: true,
                                    ),
                                    const Icon(Icons.chevron_right,
                                        color: AppColors.muted),
                                  ],
                                ),
                                onTap: () {
                                  s.reports.resetFilters();
                                  s.reports.setDeptFilter(d.id);
                                  s.shell.go(ShellViewModel.laporan);
                                },
                              ),
                              if (d != s.reports.scopedDepartments.last)
                                const Divider(indent: 16, endIndent: 16),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(Icons.shield_outlined,
                              size: 14, color: AppColors.muted),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Data dibatasi sesuai unit tanggung jawab Anda.',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Color _summaryColor(String s) => switch (s) {
        'Perlu tindak lanjut' => AppColors.warning,
        'Dalam review' => AppColors.info,
        _ => AppColors.success,
      };
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 10),
              Text(value,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800)),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
              Text(caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityBanner extends StatelessWidget {
  const _PriorityBanner({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warning.withAlpha(20),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.priority_high_rounded, color: AppColors.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Prioritas hari ini',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning)),
                    const SizedBox(height: 2),
                    Text(text, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              const Text('Tinjau',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.warning)),
              const Icon(Icons.chevron_right, color: AppColors.warning),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.soon = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon,
                color: soon
                    ? AppColors.muted.withAlpha(110)
                    : AppColors.primary),
          ),
          const SizedBox(height: 6),
          soon
              ? SoonText(label,
                  style: style, maxLines: 2, textAlign: TextAlign.center)
              : Text(label,
                  style: style,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
