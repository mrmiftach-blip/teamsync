import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../viewmodels/shell_viewmodel.dart';
import '../../widgets/common.dart';

class ReportDetailView extends StatefulWidget {
  const ReportDetailView({super.key, required this.reportId});

  final String reportId;

  @override
  State<ReportDetailView> createState() => _ReportDetailViewState();
}

class _ReportDetailViewState extends State<ReportDetailView> {
  final _replyCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _replyCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final s = AppScope.of(context);
    final user = s.auth.currentUser!;
    final text = _replyCtrl.text.trim();
    if (text.isEmpty) return;
    s.reports.addComment(widget.reportId, user.name, user.role.label, text);
    _replyCtrl.clear();
    FocusScope.of(context).unfocus();
    showSnack(context, 'Balasan terkirim');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _markDone() async {
    final s = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tandai selesai?'),
        content: const Text(
            'Laporan akan ditutup dan penanggung jawab akan menerima notifikasi.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, selesai'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      s.reports.markDone(widget.reportId);
      showSnack(context, 'Laporan ditandai selesai');
    }
  }

  void _goToKendala() {
    final s = AppScope.of(context);
    final r = s.reports.byId(widget.reportId);
    if (r != null && r.status != ReportStatus.selesai) {
      s.reports.markFollowUp(r.id);
    }
    s.kendala.setDeptFilter(null);
    s.shell.go(ShellViewModel.kendala);
    Navigator.popUntil(context, ModalRoute.withName(Routes.home));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([s.reports, s.kendala]),
      builder: (context, _) {
        final r = s.reports.byId(widget.reportId);
        if (r == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
                icon: Icons.description_outlined,
                title: 'Laporan tidak ditemukan'),
          );
        }
        final kendala = s.kendala.byId(r.relatedKendalaId);
        final done = r.status == ReportStatus.selesai;

        return Scaffold(
          appBar: AppBar(
            title: Text(r.id),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'Opsi lainnya',
                onSelected: (v) => Routes.openSoon(context, v),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'Bagikan laporan',
                      child: SoonText('Bagikan laporan')),
                  PopupMenuItem(
                      value: 'Unduh PDF', child: SoonText('Unduh PDF')),
                  PopupMenuItem(
                      value: 'Riwayat perubahan',
                      child: SoonText('Riwayat perubahan')),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    // ---------------- Identitas laporan
                    Text(r.title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(r.status.label, r.status.color),
                        StatusBadge('Prioritas ${r.priority.label}',
                            r.priority.color),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            _InfoRow('Departemen',
                                '${s.reports.deptName(r.deptId)} · ${r.deptId}'),
                            _InfoRow('Penanggung jawab', r.pic),
                            _InfoRow('Kategori', r.category),
                            _InfoRow('Diperbarui', fmtDateTime(r.updated)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ---------------- Indikator
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.indicator,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _Metric('Target', '${_n(r.target)}%'),
                                _Metric('Realisasi', '${_n(r.realisasi)}%'),
                                _Metric(
                                  'Selisih',
                                  '${r.gap >= 0 ? '+' : '−'}${_n(r.gap.abs())} poin',
                                  color: r.gap < 0
                                      ? AppColors.danger
                                      : AppColors.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: r.target == 0
                                    ? 0.0
                                    : (r.realisasi / r.target)
                                        .clamp(0.0, 1.0)
                                        .toDouble(),
                                backgroundColor: AppColors.border,
                                color: r.gap < 0
                                    ? AppColors.warning
                                    : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ---------------- Kendala terkait
                    if (kendala != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.report_problem_outlined,
                              color: AppColors.danger),
                          title: Text('Kendala terkait: ${kendala.title}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text('Tahap: ${kendala.stage.longLabel}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _goToKendala,
                        ),
                      ),
                    ],

                    // ---------------- Thread komentar
                    const SectionHeader('Thread komentar'),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 10),
                      child: Text('Baca dan balas kapan saja — tanpa rapat.',
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                    ),
                    if (r.comments.isEmpty)
                      const EmptyState(
                        icon: Icons.forum_outlined,
                        title: 'Belum ada komentar',
                        message: 'Mulai diskusi dengan menulis balasan di bawah.',
                      ),
                    for (final c in r.comments) _CommentBubble(c),

                    // ---------------- Aksi
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _goToKendala,
                            icon: const Icon(Icons.view_kanban_outlined),
                            label: const Text('Tindak lanjut'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: done ? null : _markDone,
                            icon: const Icon(Icons.check),
                            label: Text(done ? 'Sudah selesai' : 'Tandai selesai'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ---------------- Input balasan
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Lampiran (segera)',
                        onPressed: () =>
                            Routes.openSoon(context, 'Lampiran komentar'),
                        icon: Icon(Icons.attach_file,
                            color: AppColors.muted.withAlpha(110)),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _replyCtrl,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Tulis balasan atau progres…',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        tooltip: 'Kirim balasan',
                        onPressed: _send,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _CommentBubble extends StatelessWidget {
  const _CommentBubble(this.c);

  final Comment c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Balasan tindak lanjut diberi indentasi agar alur thread terbaca.
      padding: EdgeInsets.only(left: c.isFollowUp ? 24 : 0, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(c.author, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.isFollowUp
                    ? AppColors.primary.withAlpha(14)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: c.isFollowUp
                        ? AppColors.primary.withAlpha(60)
                        : AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text(c.author,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('· ${c.role}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                      if (c.isFollowUp)
                        const StatusBadge('Tindak lanjut', AppColors.primary,
                            dense: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(c.text, style: const TextStyle(height: 1.35)),
                  const SizedBox(height: 6),
                  Text(fmtDateTime(c.time),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
