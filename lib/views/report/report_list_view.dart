import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/report_card.dart';

class ReportListView extends StatefulWidget {
  const ReportListView({super.key});

  @override
  State<ReportListView> createState() => _ReportListViewState();
}

class _ReportListViewState extends State<ReportListView> {
  final _searchCtrl = TextEditingController();

  late final _vm = AppScope.of(context).reports;
  bool _listening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_listening) {
      _vm.addListener(_syncSearch);
      _listening = true;
    }
  }

  /// Sinkronkan kolom cari bila filter di-reset dari layar lain.
  void _syncSearch() {
    if (_searchCtrl.text != _vm.query) _searchCtrl.text = _vm.query;
  }

  @override
  void dispose() {
    if (_listening) _vm.removeListener(_syncSearch);
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Bottom sheet pilihan tunggal untuk filter.
  Future<void> _pick<T>({
    required String title,
    required List<(T?, String)> options,
    required T? current,
    required void Function(T?) onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            for (final (value, label) in options)
              ListTile(
                title: Text(label),
                trailing: value == current
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () {
                  onSelected(value);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final vm = s.reports;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final list = vm.filtered;
        final deptLabel =
            vm.deptFilter == null ? 'Departemen' : vm.deptName(vm.deptFilter!);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar laporan'),
            actions: [
              if (vm.hasActiveFilter || vm.query.isNotEmpty)
                TextButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    vm.resetFilters();
                  },
                  child: const Text('Reset'),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab-laporan',
            onPressed: () => Navigator.pushNamed(context, Routes.reportForm),
            icon: const Icon(Icons.add),
            label: const Text('Kirim laporan'),
          ),
          body: Column(
            children: [
              // ---------------- Pencarian
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: vm.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari judul laporan atau Department ID…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: vm.query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchCtrl.clear();
                              vm.setQuery('');
                            },
                          ),
                  ),
                ),
              ),

              // ---------------- Filter chips
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FilterChip(
                      label: deptLabel,
                      active: vm.deptFilter != null,
                      onTap: () => _pick<String>(
                        title: 'Filter departemen',
                        current: vm.deptFilter,
                        options: [
                          (null, 'Semua departemen'),
                          for (final d in vm.scopedDepartments)
                            (d.id, d.label),
                        ],
                        onSelected: vm.setDeptFilter,
                      ),
                    ),
                    _FilterChip(
                      label: vm.statusFilter?.label ?? 'Status',
                      active: vm.statusFilter != null,
                      onTap: () => _pick<ReportStatus>(
                        title: 'Filter status',
                        current: vm.statusFilter,
                        options: [
                          (null, 'Semua status'),
                          for (final st in ReportStatus.values) (st, st.label),
                        ],
                        onSelected: vm.setStatusFilter,
                      ),
                    ),
                    _FilterChip(
                      label: vm.priorityFilter?.label ?? 'Prioritas',
                      active: vm.priorityFilter != null,
                      onTap: () => _pick<Priority>(
                        title: 'Filter prioritas',
                        current: vm.priorityFilter,
                        options: [
                          (null, 'Semua prioritas'),
                          for (final p in Priority.values) (p, p.label),
                        ],
                        onSelected: vm.setPriorityFilter,
                      ),
                    ),
                    // Belum dikembangkan → kabur
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: Icon(Icons.calendar_month_outlined,
                            size: 18, color: AppColors.muted.withAlpha(120)),
                        label: const SoonText('Tanggal'),
                        onPressed: () =>
                            Routes.openSoon(context, 'Filter tanggal'),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Row(
                  children: [
                    Text('${list.length} laporan ditemukan',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),

              // ---------------- Daftar
              Expanded(
                child: list.isEmpty
                    ? ListView(children: [
                        EmptyState(
                          icon: Icons.search_off,
                          title: 'Laporan tidak ditemukan',
                          message: 'Coba ubah kata kunci atau filter.',
                          action: 'Reset filter',
                          onAction: () {
                            _searchCtrl.clear();
                            vm.resetFilters();
                          },
                        ),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: list.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final r = list[i];
                          return ReportCard(
                            report: r,
                            deptName: vm.deptName(r.deptId),
                            onTap: () {
                              if (r.status == ReportStatus.draft) {
                                // Draft → kembali ke form untuk dilengkapi
                                Navigator.pushNamed(context, Routes.reportForm,
                                    arguments: ReportFormArgs(draftId: r.id));
                              } else {
                                Navigator.pushNamed(
                                    context, Routes.reportDetail,
                                    arguments: r.id);
                              }
                            },
                          );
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        backgroundColor:
            active ? AppColors.primary.withAlpha(24) : Colors.white,
        side: BorderSide(
            color: active ? AppColors.primary : AppColors.border),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.primaryDark : AppColors.text,
                )),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        onPressed: onTap,
      ),
    );
  }
}
