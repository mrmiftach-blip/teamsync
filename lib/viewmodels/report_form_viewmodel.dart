import 'package:flutter/foundation.dart';

import '../data/models.dart';

/// State form "Kirim Laporan" dengan mandatory tagging (4 tag wajib).
class ReportFormViewModel extends ChangeNotifier {
  ReportFormViewModel({Report? draft, String? deptId}) {
    if (draft != null) {
      editingId = draft.id;
      title = draft.title;
      this.deptId = draft.deptId;
      category = draft.category;
      priority = draft.priority;
      pic = draft.pic;
      indicator = draft.indicator;
      target = _fmt(draft.target);
      realisasi = _fmt(draft.realisasi);
      notes = draft.notes;
    } else {
      this.deptId = deptId;
    }
  }

  String? editingId;
  String title = '';
  String? deptId;
  String? category;
  Priority? priority;
  String? pic;
  String indicator = '';
  String target = '';
  String realisasi = '';
  String notes = '';
  bool triedSubmit = false;

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  void set(void Function() change) {
    change();
    notifyListeners();
  }

  /// Daftar tag wajib yang belum diisi.
  List<String> get missingTags => [
        if (deptId == null) 'Department ID',
        if (category == null) 'Kategori',
        if (priority == null) 'Prioritas',
        if (pic == null) 'Penanggung jawab',
      ];

  bool get titleOk => title.trim().isNotEmpty;

  double? get targetValue => double.tryParse(target.replaceAll(',', '.'));
  double? get realisasiValue => double.tryParse(realisasi.replaceAll(',', '.'));

  bool get numbersOk => targetValue != null && realisasiValue != null;

  bool get canSubmit => missingTags.isEmpty && titleOk && numbersOk;

  int get completedTags => 4 - missingTags.length;

  void markTried() {
    triedSubmit = true;
    notifyListeners();
  }
}
