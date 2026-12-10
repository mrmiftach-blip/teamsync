import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

class StrukturView extends StatelessWidget {
  const StrukturView({super.key});

  void _showDetail(BuildContext context, Department d) {
    final org = AppScope.of(context).org;
    org.select(d.id);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('UNIT TERPILIH',
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(d.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _row('Tingkat', d.level.label),
              _row('Department ID', d.id),
              _row('Penanggung jawab', '${d.head} · ${d.headRole}'),
              _row('Jenis unit', d.center),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(d.valid ? Icons.verified : Icons.error_outline,
                      size: 18,
                      color: d.valid ? AppColors.success : AppColors.danger),
                  const SizedBox(width: 6),
                  Text(d.valid ? 'ID terdaftar dan valid' : 'ID belum valid',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color:
                              d.valid ? AppColors.success : AppColors.danger)),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: d.level == UnitLevel.organisasi || !d.valid
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        Navigator.pushNamed(context, Routes.reportForm,
                            arguments: ReportFormArgs(deptId: d.id));
                      },
                icon: const Icon(Icons.post_add),
                label: const Text('Gunakan unit ini untuk laporan'),
              ),
              if (d.level == UnitLevel.organisasi)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Pilih departemen/sub-unit untuk tagging laporan.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
                width: 140,
                child: Text(l, style: const TextStyle(color: AppColors.muted))),
            Expanded(
                child: Text(v,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final org = AppScope.of(context).org;

    return ListenableBuilder(
      listenable: org,
      builder: (context, _) {
        final rows = <Widget>[];
        void walk(Department d, int depth) {
          rows.add(_NodeTile(
            d: d,
            depth: depth,
            hasChildren: org.hasChildren(d.id),
            expanded: org.isExpanded(d.id),
            selected: org.selectedId == d.id,
            onToggle: () => org.toggle(d.id),
            onTap: () => _showDetail(context, d),
          ));
          if (org.isExpanded(d.id)) {
            for (final c in org.childrenOf(d.id)) {
              walk(c, depth + 1);
            }
          }
        }

        final root = org.root;
        if (root != null) walk(root, 0);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Struktur organisasi'),
            actions: [
              PopupMenuButton<int>(
                onSelected: (v) => v == 0 ? org.expandAll() : org.collapseAll(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 0, child: Text('Buka semua')),
                  PopupMenuItem(value: 1, child: Text('Tutup semua')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              const Text(
                'Organisasi › Departemen › Sub-Departemen › Tim',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              Card(child: Column(children: rows)),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.touch_app_outlined,
                      size: 16, color: AppColors.muted),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Ketuk nama unit untuk detail. Department ID wajib valid untuk tagging laporan.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: MenuTile(
                  icon: Icons.edit_note,
                  title: 'Kelola struktur & unit',
                  subtitle: 'Tambah, ubah, atau nonaktifkan unit',
                  soon: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NodeTile extends StatelessWidget {
  const _NodeTile({
    required this.d,
    required this.depth,
    required this.hasChildren,
    required this.expanded,
    required this.selected,
    required this.onToggle,
    required this.onTap,
  });

  final Department d;
  final int depth;
  final bool hasChildren;
  final bool expanded;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary.withAlpha(16) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8 + depth * 18.0, 6, 12, 6),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: hasChildren
                    ? IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: expanded ? 'Tutup' : 'Buka',
                        onPressed: onToggle,
                        icon: Icon(expanded
                            ? Icons.expand_more
                            : Icons.chevron_right),
                      )
                    : const Icon(Icons.subdirectory_arrow_right,
                        size: 16, color: AppColors.muted),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.level == UnitLevel.organisasi ||
                              d.level == UnitLevel.tim
                          ? d.name
                          : '${d.level.label} ${d.name}',
                      style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600),
                    ),
                    Text('Department ID: ${d.id}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              if (d.valid)
                const Icon(Icons.verified, size: 16, color: AppColors.success),
            ],
          ),
        ),
      ),
    );
  }
}
