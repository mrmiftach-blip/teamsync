import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/dummy_repository.dart';
import '../../data/models.dart';
import '../../viewmodels/report_form_viewmodel.dart';
import '../../widgets/common.dart';

class ReportFormView extends StatefulWidget {
  const ReportFormView({super.key, required this.args});

  final ReportFormArgs args;

  @override
  State<ReportFormView> createState() => _ReportFormViewState();
}

class _ReportFormViewState extends State<ReportFormView> {
  ReportFormViewModel? _vm;
  final _title = TextEditingController();
  final _indicator = TextEditingController();
  final _target = TextEditingController();
  final _realisasi = TextEditingController();
  final _notes = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_vm != null) return;
    final reports = AppScope.of(context).reports;
    final draft = widget.args.draftId == null
        ? null
        : reports.byId(widget.args.draftId!);
    _vm = ReportFormViewModel(draft: draft, deptId: widget.args.deptId);
    _title.text = _vm!.title;
    _indicator.text = _vm!.indicator;
    _target.text = _vm!.target;
    _realisasi.text = _vm!.realisasi;
    _notes.text = _vm!.notes;
  }

  @override
  void dispose() {
    _vm?.dispose();
    for (final c in [_title, _indicator, _target, _realisasi, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _saving = false;

  Future<void> _save({required bool asDraft}) async {
    if (_saving) return;
    final vm = _vm!;
    final s = AppScope.of(context);
    final user = s.auth.currentUser!;

    if (!asDraft) {
      vm.markTried();
      if (!vm.canSubmit) {
        showSnack(context, 'Lengkapi isian wajib terlebih dahulu.');
        return;
      }
    } else if (!vm.titleOk) {
      vm.markTried();
      showSnack(context, 'Isi judul laporan untuk menyimpan draft.');
      return;
    }

    setState(() => _saving = true);
    late final String id;
    try {
      id = await s.reports.save(
      existingId: vm.editingId,
      title: vm.title.trim(),
      deptId: vm.deptId ?? s.reports.taggableUnits.first.id,
      pic: vm.pic ?? user.name,
      priority: vm.priority ?? Priority.sedang,
      category: vm.category ?? DummyRepository.categories.first,
      indicator: vm.indicator.trim().isEmpty ? vm.title.trim() : vm.indicator.trim(),
      target: vm.targetValue ?? 0,
      realisasi: vm.realisasiValue ?? 0,
      notes: vm.notes,
      asDraft: asDraft,
      authorName: user.name,
      authorRole: user.role.label,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Gagal menyimpan ke database: $e');
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);

    if (asDraft) {
      showSnack(context, 'Draft tersimpan. Lanjutkan kapan saja dari Daftar laporan.');
      Navigator.pop(context);
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
        title: const Text('Laporan berhasil dikirim'),
        content: Text(
          '${vm.title} • ${vm.deptId}\nPenanggung jawab: ${vm.pic}\nStatus: Dalam review',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Tutup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacementNamed(context, Routes.reportDetail,
                  arguments: id);
            },
            child: const Text('Lihat laporan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm!;
    final reports = AppScope.of(context).reports;
    final units = reports.taggableUnits;
    final people =
        reports.people.isEmpty ? DummyRepository.people : reports.people;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final showErr = vm.triedSubmit;
        String? err(bool bad) => showErr && bad ? 'Wajib dipilih' : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(vm.editingId == null ? 'Kirim laporan' : 'Lanjutkan draft'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // ---------------- Progres tag wajib
              _TagProgress(done: vm.completedTags, missing: vm.missingTags),
              if (showErr && vm.missingTags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withAlpha(18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.danger.withAlpha(60)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.danger),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pengiriman ditahan. Lengkapi: ${vm.missingTags.join(', ')}.',
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SectionHeader('Informasi laporan'),
              TextField(
                controller: _title,
                onChanged: (v) => vm.set(() => vm.title = v),
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Judul laporan *',
                  errorText: showErr && !vm.titleOk ? 'Judul wajib diisi' : null,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: units.any((u) => u.id == vm.deptId) ? vm.deptId : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Department ID *',
                  errorText: err(vm.deptId == null),
                  helperText: 'Hanya ID terdaftar & valid',
                ),
                items: [
                  for (final u in units)
                    DropdownMenuItem(value: u.id, child: Text(u.label)),
                ],
                onChanged: (v) => vm.set(() => vm.deptId = v),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, Routes.struktur),
                  icon: const Icon(Icons.account_tree_outlined, size: 18),
                  label: const Text('Cek di struktur organisasi'),
                ),
              ),
              DropdownButtonFormField<String>(
                value: DummyRepository.categories.contains(vm.category)
                    ? vm.category
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Kategori *',
                  errorText: err(vm.category == null),
                ),
                items: [
                  for (final c in DummyRepository.categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => vm.set(() => vm.category = v),
              ),
              const SizedBox(height: 16),
              Text('Tingkat prioritas *',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: err(vm.priority == null) != null
                          ? AppColors.danger
                          : AppColors.text)),
              const SizedBox(height: 8),
              SegmentedButton<Priority>(
                emptySelectionAllowed: true,
                showSelectedIcon: false,
                segments: [
                  for (final p in Priority.values)
                    ButtonSegment(value: p, label: Text(p.label)),
                ],
                selected: {if (vm.priority != null) vm.priority!},
                onSelectionChanged: (sel) =>
                    vm.set(() => vm.priority = sel.isEmpty ? null : sel.first),
              ),
              if (err(vm.priority == null) != null)
                const Padding(
                  padding: EdgeInsets.only(top: 6, left: 12),
                  child: Text('Wajib dipilih',
                      style: TextStyle(color: AppColors.danger, fontSize: 12)),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: people.contains(vm.pic) ? vm.pic : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Penanggung jawab *',
                  errorText: err(vm.pic == null),
                ),
                items: [
                  for (final p in people)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => vm.set(() => vm.pic = v),
              ),

              const SectionHeader('Indikator kinerja'),
              TextField(
                controller: _indicator,
                onChanged: (v) => vm.set(() => vm.indicator = v),
                decoration: const InputDecoration(
                  labelText: 'Indikator',
                  hintText: 'cth. Ketepatan pengiriman',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _target,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => vm.set(() => vm.target = v),
                      decoration: InputDecoration(
                        labelText: 'Target (%) *',
                        errorText: showErr && vm.targetValue == null
                            ? 'Angka'
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _realisasi,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => vm.set(() => vm.realisasi = v),
                      decoration: InputDecoration(
                        labelText: 'Realisasi (%) *',
                        errorText: showErr && vm.realisasiValue == null
                            ? 'Angka'
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notes,
                minLines: 3,
                maxLines: 6,
                onChanged: (v) => vm.set(() => vm.notes = v),
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Catatan pendukung',
                  hintText: 'Jelaskan hasil, kendala, dan dukungan yang dibutuhkan…',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              // Belum dikembangkan → kabur
              Card(
                child: MenuTile(
                  icon: Icons.attach_file,
                  title: 'Lampirkan file',
                  subtitle: 'Foto, PDF, atau Excel',
                  soon: true,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : () => _save(asDraft: false),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      vm.canSubmit ? AppColors.primary : AppColors.muted,
                ),
                icon: const Icon(Icons.send),
                label: Text(vm.canSubmit
                    ? 'Kirim laporan'
                    : 'Kirim laporan (${vm.completedTags}/4 tag)'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _saving ? null : () => _save(asDraft: true),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Simpan draft'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TagProgress extends StatelessWidget {
  const _TagProgress({required this.done, required this.missing});

  final int done;
  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    final complete = done == 4;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(complete ? Icons.verified : Icons.label_outline,
                    color: complete ? AppColors.success : AppColors.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    complete
                        ? 'Semua tag wajib lengkap'
                        : 'Tag wajib: $done dari 4 terisi',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: done / 4,
                backgroundColor: AppColors.border,
                color: complete ? AppColors.success : AppColors.warning,
              ),
            ),
            if (!complete) ...[
              const SizedBox(height: 8),
              Text('Belum: ${missing.join(' • ')}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ],
        ),
      ),
    );
  }
}
