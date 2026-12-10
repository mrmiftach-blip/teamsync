import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';
import 'notification_viewmodel.dart';

class ReportViewModel extends ChangeNotifier {
  ReportViewModel(this._repo, this._notif);

  final TeamSyncRepository _repo;
  final NotificationViewModel _notif;

  final List<Report> _all = [];
  final List<Department> departments = [];
  final List<String> people = [];

  Set<String> _scope = {};
  int _seq = 1;

  // Filter
  String query = '';
  String? deptFilter;
  ReportStatus? statusFilter;
  Priority? priorityFilter;

  /// Muat ulang semua data laporan dari database.
  Future<void> load() async {
    final results = await Future.wait([
      _repo.reports(),
      _repo.departments(),
      _repo.peopleNames(),
    ]);
    _all
      ..clear()
      ..addAll(results[0] as List<Report>);
    departments
      ..clear()
      ..addAll(results[1] as List<Department>);
    people
      ..clear()
      ..addAll(results[2] as List<String>);

    // Nomor laporan berikutnya = nomor terbesar + 1.
    var maxNo = 0;
    for (final r in _all) {
      final n = int.tryParse(r.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      if (n > maxNo) maxNo = n;
    }
    _seq = maxNo + 1;
    notifyListeners();
  }

  void setScope(Set<String> ids) {
    _scope = ids;
    resetFilters(notify: false);
    notifyListeners();
  }

  /// Departemen level "departemen" dalam lingkup akses user.
  List<Department> get scopedDepartments => departments
      .where((d) => d.level == UnitLevel.departemen && _inScope(d.id))
      .toList();

  /// Semua unit (termasuk sub-dept & tim) yang valid untuk tagging.
  List<Department> get taggableUnits => departments
      .where(
          (d) => d.level != UnitLevel.organisasi && d.valid && _inScope(d.id))
      .toList();

  bool _inScope(String deptId) =>
      _scope.isEmpty ||
      _scope.any((s) => deptId == s || deptId.startsWith('$s-'));

  Department? dept(String id) {
    for (final d in departments) {
      if (d.id == id) return d;
    }
    return null;
  }

  String deptName(String id) => dept(id)?.name ?? id;

  List<Report> get visible => _all.where((r) => _inScope(r.deptId)).toList();

  List<Report> get filtered {
    final q = query.trim().toLowerCase();
    final list = visible.where((r) {
      if (q.isNotEmpty &&
          !r.title.toLowerCase().contains(q) &&
          !r.deptId.toLowerCase().contains(q) &&
          !r.id.toLowerCase().contains(q)) {
        return false;
      }
      if (deptFilter != null && !r.deptId.startsWith(deptFilter!)) return false;
      if (statusFilter != null && r.status != statusFilter) return false;
      if (priorityFilter != null && r.priority != priorityFilter) return false;
      return true;
    }).toList();
    list.sort((a, b) => b.updated.compareTo(a.updated));
    return list;
  }

  bool get hasActiveFilter =>
      deptFilter != null || statusFilter != null || priorityFilter != null;

  int countForDept(String deptId) =>
      visible.where((r) => r.deptId.startsWith(deptId)).length;

  int get pendingFollowUp =>
      visible.where((r) => r.status == ReportStatus.tindakLanjut).length;

  Report? byId(String id) {
    for (final r in _all) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Laporan dengan selisih negatif terbesar → "Prioritas hari ini".
  Report? get topPriority {
    final open = visible
        .where((r) =>
            r.status != ReportStatus.selesai &&
            r.status != ReportStatus.draft &&
            r.gap < 0)
        .toList()
      ..sort((a, b) => a.gap.compareTo(b.gap));
    return open.isEmpty ? null : open.first;
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setDeptFilter(String? v) {
    deptFilter = v;
    notifyListeners();
  }

  void setStatusFilter(ReportStatus? v) {
    statusFilter = v;
    notifyListeners();
  }

  void setPriorityFilter(Priority? v) {
    priorityFilter = v;
    notifyListeners();
  }

  void resetFilters({bool notify = true}) {
    query = '';
    deptFilter = null;
    statusFilter = null;
    priorityFilter = null;
    if (notify) notifyListeners();
  }

  /// Simpan laporan (baru atau draft lama) ke database. Mengembalikan ID.
  Future<String> save({
    String? existingId,
    required String title,
    required String deptId,
    required String pic,
    required Priority priority,
    required String category,
    required String indicator,
    required double target,
    required double realisasi,
    required String notes,
    required bool asDraft,
    required String authorName,
    required String authorRole,
  }) async {
    final status = asDraft ? ReportStatus.draft : ReportStatus.review;
    Report? r = existingId == null ? null : byId(existingId);
    if (r == null) {
      r = Report(
        id: 'LAP-${(_seq++).toString().padLeft(3, '0')}',
        title: title,
        deptId: deptId,
        pic: pic,
        status: status,
        priority: priority,
        category: category,
        indicator: indicator,
        target: target,
        realisasi: realisasi,
        notes: notes,
        updated: DateTime.now(),
      );
      _all.add(r);
    } else {
      r
        ..title = title
        ..deptId = deptId
        ..pic = pic
        ..status = status
        ..priority = priority
        ..category = category
        ..indicator = indicator
        ..target = target
        ..realisasi = realisasi
        ..notes = notes
        ..updated = DateTime.now();
    }
    await _repo.upsertReport(r);

    if (!asDraft && notes.trim().isNotEmpty && r.comments.isEmpty) {
      final c = Comment(
        author: authorName,
        role: authorRole,
        time: DateTime.now(),
        text: notes.trim(),
      );
      r.comments.add(c);
      await _repo.addComment(r.id, c);
    }
    if (!asDraft) {
      await _notif.push(
        type: NotifType.laporan,
        title: 'Laporan terkirim',
        subtitle: '${r.deptId} • ${r.title} • $pic',
        reportId: r.id,
      );
    }
    notifyListeners();
    return r.id;
  }

  Future<void> addComment(
      String reportId, String author, String role, String text,
      {bool followUp = false}) async {
    final r = byId(reportId);
    if (r == null || text.trim().isEmpty) return;
    final c = Comment(
      author: author,
      role: role,
      time: DateTime.now(),
      text: text.trim(),
      isFollowUp: followUp,
    );
    r.comments.add(c);
    r.updated = DateTime.now();
    notifyListeners();
    await _repo.addComment(reportId, c);
    await _repo.upsertReport(r);
  }

  Future<void> markDone(String reportId) async {
    final r = byId(reportId);
    if (r == null) return;
    r.status = ReportStatus.selesai;
    r.updated = DateTime.now();
    notifyListeners();
    await _repo.upsertReport(r);
    await _notif.push(
      type: NotifType.status,
      title: 'Laporan ditandai selesai',
      subtitle: '${r.deptId} • ${r.title}',
      reportId: r.id,
    );
  }

  Future<void> markFollowUp(String reportId) async {
    final r = byId(reportId);
    if (r == null) return;
    r.status = ReportStatus.tindakLanjut;
    r.updated = DateTime.now();
    notifyListeners();
    await _repo.upsertReport(r);
  }
}
