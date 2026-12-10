import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';

class OrgViewModel extends ChangeNotifier {
  OrgViewModel(this._repo);

  final TeamSyncRepository _repo;
  final List<Department> units = [];
  final Set<String> _expanded = {'ORG-01', 'OPS-01', 'OPS-01-S1'};
  String selectedId = 'OPS-01';

  Future<void> load() async {
    units
      ..clear()
      ..addAll(await _repo.departments());
    if (!units.any((u) => u.id == selectedId) && units.isNotEmpty) {
      selectedId = units.first.id;
    }
    notifyListeners();
  }

  Department? get root {
    for (final u in units) {
      if (u.parentId == null) return u;
    }
    return null;
  }

  List<Department> childrenOf(String id) =>
      units.where((u) => u.parentId == id).toList();

  bool hasChildren(String id) => units.any((u) => u.parentId == id);

  bool isExpanded(String id) => _expanded.contains(id);

  void toggle(String id) {
    if (!_expanded.remove(id)) _expanded.add(id);
    notifyListeners();
  }

  void select(String id) {
    selectedId = id;
    notifyListeners();
  }

  void expandAll() {
    _expanded.addAll(units.map((u) => u.id));
    notifyListeners();
  }

  void collapseAll() {
    _expanded.clear();
    final r = root;
    if (r != null) _expanded.add(r.id);
    notifyListeners();
  }
}
