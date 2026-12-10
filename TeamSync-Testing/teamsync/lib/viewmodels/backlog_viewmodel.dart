import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';

/// Product Backlog (Agile / Scrum) yang tersimpan di database.
class BacklogViewModel extends ChangeNotifier {
  BacklogViewModel(this._repo);

  final TeamSyncRepository _repo;

  final List<Sprint> sprints = [];
  final List<UserStory> stories = [];
  final List<BacklogItem> _items = [];

  /// null = semua sprint
  int? sprintFilter;
  BacklogStatus? statusFilter;

  Future<void> load() async {
    final r = await Future.wait([
      _repo.sprints(),
      _repo.userStories(),
      _repo.backlogItems(),
    ]);
    sprints
      ..clear()
      ..addAll(r[0] as List<Sprint>);
    stories
      ..clear()
      ..addAll(r[1] as List<UserStory>);
    _items
      ..clear()
      ..addAll(r[2] as List<BacklogItem>);
    notifyListeners();
  }

  List<BacklogItem> get allItems => List.unmodifiable(_items);

  List<BacklogItem> get filtered => _items
      .where((i) => sprintFilter == null || i.sprint == sprintFilter)
      .where((i) => statusFilter == null || i.status == statusFilter)
      .toList();

  /// Item yang lolos filter, dikelompokkan per user story (urutan backlog).
  List<(UserStory, List<BacklogItem>)> get groupedByStory {
    final f = filtered;
    return [
      for (final s in stories)
        if (f.any((i) => i.storyId == s.id))
          (s, f.where((i) => i.storyId == s.id).toList()),
    ];
  }

  Sprint? sprint(int no) {
    for (final s in sprints) {
      if (s.no == no) return s;
    }
    return null;
  }

  List<BacklogItem> itemsInSprint(int no) =>
      _items.where((i) => i.sprint == no).toList();

  int days(Iterable<BacklogItem> items) =>
      items.fold<int>(0, (sum, i) => sum + i.estimate);

  int doneDays(Iterable<BacklogItem> items) =>
      days(items.where((i) => i.status == BacklogStatus.done));

  int doneCount(Iterable<BacklogItem> items) =>
      items.where((i) => i.status == BacklogStatus.done).length;

  /// Progres 0..1 = item Selesai / jumlah item (sama dengan Sheet).
  double progress(Iterable<BacklogItem> items) {
    final total = items.length;
    return total == 0 ? 0.0 : doneCount(items) / total;
  }

  int countStatus(BacklogStatus s) =>
      _items.where((i) => i.status == s).length;

  /// Sprint berjalan = sprint pertama yang belum 100% Done.
  int? get activeSprint {
    for (final s in sprints) {
      final items = itemsInSprint(s.no);
      if (items.any((i) => i.status != BacklogStatus.done)) return s.no;
    }
    return null;
  }

  void setSprintFilter(int? v) {
    sprintFilter = v;
    notifyListeners();
  }

  void setStatusFilter(BacklogStatus? v) {
    statusFilter = v;
    notifyListeners();
  }

  Future<void> setStatus(String id, BacklogStatus status) async {
    for (final i in _items) {
      if (i.id == id) i.status = status;
    }
    notifyListeners();
    await _repo.updateBacklogStatus(id, status);
  }
}
