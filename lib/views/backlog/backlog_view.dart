import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../viewmodels/backlog_viewmodel.dart';
import '../../widgets/common.dart';

/// Product Backlog (Agile – Scrum): sprint, user story, item, size,
/// prioritas, estimasi, dan status. Data dibaca dari tabel backlog_items.
class BacklogView extends StatelessWidget {
  const BacklogView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context).backlog;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final all = vm.allItems;
        final groups = vm.groupedByStory;
        final active = vm.activeSprint;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Product Backlog'),
            actions: [
              IconButton(
                tooltip: 'Tentang metode',
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showMethod(context),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: vm.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // ---------------- Ringkasan
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('TeamSync · Scrum · sprint 2 minggu',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                        const SizedBox(height: 6),
                        Text(
                          '${(vm.progress(all) * 100).round()}% selesai',
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${vm.doneCount(all)} dari ${all.length} item • ${vm.doneDays(all)}/${vm.days(all)} hari estimasi'
                          '${active != null ? ' • Sprint berjalan: $active' : ''}',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: vm.progress(all),
                            backgroundColor: AppColors.border,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final st in BacklogStatus.values)
                              StatusBadge(
                                  '${st.label}: ${vm.countStatus(st)}',
                                  st.color,
                                  dense: true),
                            StatusBadge('${vm.stories.length} user story',
                                AppColors.primary,
                                dense: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------------- Sprint
                const SectionHeader('Sprint'),
                SizedBox(
                  height: 132,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _SprintCard(
                        title: 'Semua',
                        subtitle: 'Seluruh backlog',
                        items: all,
                        vm: vm,
                        selected: vm.sprintFilter == null,
                        onTap: () => vm.setSprintFilter(null),
                      ),
                      for (final s in vm.sprints)
                        _SprintCard(
                          title: 'Sprint ${s.no}',
                          subtitle: s.name,
                          caption: s.dates,
                          items: vm.itemsInSprint(s.no),
                          vm: vm,
                          active: s.no == active,
                          selected: vm.sprintFilter == s.no,
                          onTap: () => vm.setSprintFilter(s.no),
                        ),
                    ],
                  ),
                ),
                if (vm.sprintFilter != null &&
                    vm.sprint(vm.sprintFilter!) != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.flag_outlined,
                            size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Sprint goal: ${vm.sprint(vm.sprintFilter!)!.goal}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // ---------------- Filter status
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua status'),
                      selected: vm.statusFilter == null,
                      onSelected: (_) => vm.setStatusFilter(null),
                    ),
                    for (final st in BacklogStatus.values)
                      ChoiceChip(
                        label: Text(st.label),
                        selected: vm.statusFilter == st,
                        onSelected: (_) => vm.setStatusFilter(st),
                      ),
                  ],
                ),

                // ---------------- User story + item
                SectionHeader('User story (${groups.length})'),
                if (groups.isEmpty)
                  const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Tidak ada item',
                    message: 'Ubah filter sprint atau status.',
                  ),
                for (final (story, items) in groups) ...[
                  _StoryCard(story: story, items: items, vm: vm),
                  const SizedBox(height: 12),
                ],
                const Text(
                  'Data dari tabel backlog_items (SQLite). Urutan: prioritas & risiko tinggi di atas. '
                  'Tarik ke bawah untuk memuat ulang.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMethod(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Metode Agile (Scrum)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              SizedBox(height: 12),
              _Bullet('Sprint 2 minggu (time-boxed); tiap sprint menghasilkan versi yang bisa diuji.'),
              _Bullet('Product Owner mengurutkan backlog: prioritas & risiko tinggi di atas.'),
              _Bullet('Sprint Planning memilih item; Daily Scrum memantau progres.'),
              _Bullet('Sprint Review bersama pengguna; Retrospective memperbaiki proses.'),
              _Bullet('Menu bertuliskan kabur di aplikasi = item backlog sprint berikutnya.'),
              SizedBox(height: 8),
              Text('Size: Kecil / Sedang / Besar • Estimasi dalam hari kerja • Status: Belum → Sedang dikerjakan → Selesai.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6, right: 8),
            child: Icon(Icons.circle, size: 6, color: AppColors.primary),
          ),
          Expanded(child: Text(text, style: const TextStyle(height: 1.35))),
        ],
      ),
    );
  }
}

class _SprintCard extends StatelessWidget {
  const _SprintCard({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.vm,
    required this.selected,
    required this.onTap,
    this.caption,
    this.active = false,
  });

  final String title;
  final String subtitle;
  final String? caption;
  final List<BacklogItem> items;
  final BacklogViewModel vm;
  final bool selected;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = vm.progress(items);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: selected ? AppColors.primary.withAlpha(20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: 168,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    if (active)
                      const StatusBadge('Aktif', AppColors.info, dense: true),
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: p,
                    backgroundColor: AppColors.border,
                    color: p >= 1 ? AppColors.success : AppColors.info,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${vm.doneCount(items)}/${items.length} item • ${vm.days(items)} hari',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story, required this.items, required this.vm});

  final UserStory story;
  final List<BacklogItem> items;
  final BacklogViewModel vm;

  @override
  Widget build(BuildContext context) {
    final allOfStory = vm.allItems.where((i) => i.storyId == story.id);
    final p = vm.progress(allOfStory);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(story.id,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                    const Spacer(),
                    Text('${(p * 100).round()}%',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p >= 1
                                ? AppColors.success
                                : AppColors.muted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(story.story,
                    style: const TextStyle(fontSize: 13.5, height: 1.35)),
              ],
            ),
          ),
          const Divider(),
          for (final it in items) _ItemTile(item: it, vm: vm),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.vm});

  final BacklogItem item;
  final BacklogViewModel vm;

  void _changeStatus(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('${item.id} · ${item.item}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            for (final st in BacklogStatus.values)
              ListTile(
                leading: Icon(st.icon, color: st.color),
                title: Text(st.label),
                trailing: st == item.status
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  vm.setStatus(item.id, st);
                  Navigator.pop(ctx);
                  showSnack(context, '${item.id} → ${st.label}');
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
    final done = item.status == BacklogStatus.done;
    return InkWell(
      onTap: () => _changeStatus(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(item.status.icon, size: 20, color: item.status.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.item,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: done ? AppColors.muted : AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _Tag(item.id),
                      _Tag(item.type),
                      _Tag('Size: ${item.size}'),
                      StatusBadge(item.priority.label, item.priority.color,
                          dense: true),
                      _Tag('Sprint ${item.sprint}'),
                      _Tag('${item.estimate} hari'),
                    ],
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _changeStatus(context),
              child: Text(item.status.label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: item.status.color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 11, color: AppColors.muted)),
    );
  }
}
