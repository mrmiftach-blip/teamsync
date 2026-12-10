import 'package:flutter/foundation.dart';

import '../core/formatters.dart';
import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';
import 'notification_viewmodel.dart';

class KendalaViewModel extends ChangeNotifier {
  KendalaViewModel(this._repo, this._notif);

  final TeamSyncRepository _repo;
  final NotificationViewModel _notif;
  final List<Kendala> _all = [];
  Set<String> _scope = {};
  String? deptFilter;

  Future<void> load() async {
    _all
      ..clear()
      ..addAll(await _repo.kendala());
    notifyListeners();
  }

  void setScope(Set<String> ids) {
    _scope = ids;
    deptFilter = null;
    notifyListeners();
  }

  bool _inScope(String id) =>
      _scope.isEmpty || _scope.any((s) => id == s || id.startsWith('$s-'));

  List<Kendala> get visible => _all
      .where((k) => _inScope(k.deptId))
      .where((k) => deptFilter == null || k.deptId.startsWith(deptFilter!))
      .toList();

  List<Kendala> byStage(KendalaStage s) =>
      visible.where((k) => k.stage == s).toList();

  int get openCount =>
      visible.where((k) => k.stage != KendalaStage.selesai).length;

  Kendala? byId(String? id) {
    if (id == null) return null;
    for (final k in _all) {
      if (k.id == id) return k;
    }
    return null;
  }

  void setDeptFilter(String? v) {
    deptFilter = v;
    notifyListeners();
  }

  /// Ubah status tanpa rapat → riwayat tersimpan & notifikasi ke penanggung jawab.
  Future<void> moveTo(String id, KendalaStage stage, String byUser) async {
    final k = byId(id);
    if (k == null || k.stage == stage) return;
    final from = k.stage;
    final entry =
        '${fmtDateTime(DateTime.now())} — $byUser: ${from.label} → ${stage.label}';
    k.stage = stage;
    k.history.add(entry);
    notifyListeners();

    await _repo.updateKendalaStage(id, stage, entry);
    await _notif.push(
      type: NotifType.status,
      title: 'Status kendala diperbarui',
      subtitle: '${k.deptId} • ${k.title} → ${stage.label} • ${k.pic}',
      reportId: k.relatedReportId,
    );
  }
}
