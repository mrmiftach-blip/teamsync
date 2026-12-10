import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Papan kendala versi smartphone: 4 tab (Baru/Diproses/Menunggu/Selesai)
/// menggantikan kanban horizontal agar nyaman di layar kecil.
class KendalaBoardView extends StatelessWidget {
  const KendalaBoardView({super.key});

  static const _all = '__ALL__';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final vm = s.kendala;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final depts = s.reports.scopedDepartments;
        return DefaultTabController(
          length: KendalaStage.values.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Papan kendala'),
              actions: [
                PopupMenuButton<String>(
                  tooltip: 'Filter departemen',
                  icon: Badge(
                    isLabelVisible: vm.deptFilter != null,
                    smallSize: 8,
                    child: const Icon(Icons.filter_list),
                  ),
                  onSelected: (v) => vm.setDeptFilter(v == _all ? null : v),
                  itemBuilder: (_) => [
                    CheckedPopupMenuItem<String>(
                      value: _all,
                      checked: vm.deptFilter == null,
                      child: const Text('Semua departemen'),
                    ),
                    for (final d in depts)
                      CheckedPopupMenuItem<String>(
                        value: d.id,
                        checked: vm.deptFilter == d.id,
                        child: Text(d.label),
                      ),
                  ],
                ),
                IconButton(
                  tooltip: 'Tambah kendala (segera)',
                  onPressed: () => Routes.openSoon(context, 'Tambah kendala'),
                  icon: Icon(Icons.add_circle_outline,
                      color: AppColors.muted.withAlpha(110)),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (final st in KendalaStage.values)
                    Tab(text: '${st.label} (${vm.byStage(st).length})'),
                ],
              ),
            ),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Text(
                    '${vm.openCount} kendala terbuka • status dapat diperbarui tanpa rapat'
                    '${vm.deptFilter != null ? ' • ${vm.deptFilter}' : ''}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final st in KendalaStage.values)
                        _StageList(stage: st, items: vm.byStage(st)),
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
}

class _StageList extends StatelessWidget {
  const _StageList({required this.stage, required this.items});

  final KendalaStage stage;
  final List<Kendala> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return ListView(children: [
        EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Tidak ada kendala di tahap ${stage.label}',
        ),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _KendalaCard(k: items[i]),
    );
  }
}

class _KendalaCard extends StatelessWidget {
  const _KendalaCard({required this.k});

  final Kendala k;

  void _changeStatus(BuildContext context) {
    final s = AppScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text('Ubah status: ${k.title}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Penanggung jawab akan menerima notifikasi.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            for (final st in KendalaStage.values)
              ListTile(
                leading: Icon(Icons.circle, size: 12, color: st.color),
                title: Text(st.longLabel),
                trailing: st == k.stage
                    ? const Text('Saat ini',
                        style: TextStyle(color: AppColors.muted))
                    : null,
                enabled: st != k.stage,
                onTap: () {
                  s.kendala.moveTo(k.id, st, s.auth.currentUser?.name ?? '-');
                  Navigator.pop(ctx);
                  showSnack(context,
                      '${k.title} dipindah ke ${st.label}. Notifikasi terkirim.');
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k.title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                StatusBadge(k.stage.longLabel, k.stage.color),
                StatusBadge('Prioritas ${k.priority.label}', k.priority.color),
              ]),
              const SizedBox(height: 14),
              Text('Department ID: ${k.deptId}'),
              const SizedBox(height: 4),
              Text('Penanggung jawab: ${k.pic}'),
              const SizedBox(height: 14),
              const Text('Riwayat perubahan',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              if (k.history.isEmpty)
                const Text('Belum ada perubahan status.',
                    style: TextStyle(color: AppColors.muted)),
              for (final h in k.history)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $h', style: const TextStyle(fontSize: 13)),
                ),
              const SizedBox(height: 16),
              if (k.relatedReportId != null)
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, Routes.reportDetail,
                        arguments: k.relatedReportId);
                  },
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Buka laporan terkait'),
                ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _changeStatus(context);
                },
                icon: const Icon(Icons.sync_alt),
                label: const Text('Ubah status'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDetail(context),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: k.priority.color, width: 4)),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.deptId,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted)),
                    const SizedBox(height: 2),
                    Text(k.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusBadge(k.priority.label, k.priority.color,
                            dense: true),
                        const SizedBox(width: 8),
                        const Icon(Icons.person_outline,
                            size: 15, color: AppColors.muted),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(k.pic,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _changeStatus(context),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sync_alt, size: 20),
                    Text('Ubah', style: TextStyle(fontSize: 11)),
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
