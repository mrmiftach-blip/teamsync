import 'package:sqflite/sqflite.dart';

import '../../core/security.dart';
import '../database/app_database.dart';
import '../models.dart';

/// Satu pintu akses data untuk semua ViewModel.
/// Tahap berikutnya: ganti isi method dengan panggilan REST API
/// tanpa mengubah ViewModel maupun View.
class TeamSyncRepository {
  TeamSyncRepository(this._appDb);

  final AppDatabase _appDb;
  Database get _db => _appDb.db;

  Future<void> resetToSeed() => _appDb.resetToSeed();

  // ---------------------------------------------------------------- Auth
  Future<AppUser?> login(String email, String password) async {
    final rows = await _db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), hashPassword(password)],
      limit: 1,
    );
    return rows.isEmpty ? null : Mappers.userFromMap(rows.first);
  }

  Future<AppUser?> userByRole(UserRole role) async {
    final rows = await _db.query('users',
        where: 'role = ?', whereArgs: [role.name], limit: 1);
    return rows.isEmpty ? null : Mappers.userFromMap(rows.first);
  }

  Future<List<String>> peopleNames() async {
    final rows = await _db.rawQuery('''
      SELECT name FROM users
      UNION SELECT pic AS name FROM reports
      UNION SELECT pic AS name FROM kendala
      ORDER BY name''');
    return rows.map((r) => r['name'] as String).toList();
  }

  // ---------------------------------------------------------------- Departemen
  Future<List<Department>> departments() async {
    final rows = await _db.query('departments', orderBy: 'id');
    return rows.map(Mappers.departmentFromMap).toList();
  }

  // ---------------------------------------------------------------- Laporan
  Future<List<Report>> reports() async {
    final rows = await _db.query('reports', orderBy: 'updated_at DESC');
    final cRows = await _db.query('comments', orderBy: 'created_at ASC');

    final byReport = <String, List<Comment>>{};
    for (final c in cRows) {
      (byReport[c['report_id'] as String] ??= [])
          .add(Mappers.commentFromMap(c));
    }
    return rows.map((m) {
      final r = Mappers.reportFromMap(m);
      r.comments.addAll(byReport[r.id] ?? const []);
      return r;
    }).toList();
  }

  Future<void> upsertReport(Report r) => _db.insert(
        'reports',
        Mappers.reportToMap(r),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> addComment(String reportId, Comment c) =>
      _db.insert('comments', Mappers.commentToMap(reportId, c));

  // ---------------------------------------------------------------- Kendala
  Future<List<Kendala>> kendala() async {
    final rows = await _db.query('kendala', orderBy: 'id');
    final hRows = await _db.query('kendala_history', orderBy: 'created_at ASC');
    final hist = <String, List<String>>{};
    for (final h in hRows) {
      (hist[h['kendala_id'] as String] ??= []).add(h['entry'] as String);
    }
    return rows
        .map((m) => Mappers.kendalaFromMap(m,
            history: hist[m['id'] as String] ?? const []))
        .toList();
  }

  Future<void> updateKendalaStage(
      String id, KendalaStage stage, String historyEntry) async {
    await _db.transaction((txn) async {
      await txn.update('kendala', {'stage': stage.name},
          where: 'id = ?', whereArgs: [id]);
      await txn.insert('kendala_history', {
        'kendala_id': id,
        'entry': historyEntry,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    });
  }

  // ---------------------------------------------------------------- Notifikasi
  Future<List<AppNotification>> notifications() async {
    final rows = await _db.query('notifications', orderBy: 'created_at DESC');
    return rows.map(Mappers.notificationFromMap).toList();
  }

  Future<void> addNotification(AppNotification n) =>
      _db.insert('notifications', Mappers.notificationToMap(n),
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> markNotificationRead(String id) => _db.update(
      'notifications', {'unread': 0},
      where: 'id = ?', whereArgs: [id]);

  Future<void> markAllNotificationsRead() =>
      _db.update('notifications', {'unread': 0});

  // ---------------------------------------------------------------- Product Backlog
  Future<List<Sprint>> sprints() async {
    final rows = await _db.query('sprints', orderBy: 'no');
    return rows.map(Mappers.sprintFromMap).toList();
  }

  Future<List<UserStory>> userStories() async {
    final rows = await _db.query('user_stories', orderBy: 'id');
    return rows.map(Mappers.storyFromMap).toList();
  }

  Future<List<BacklogItem>> backlogItems() async {
    final rows = await _db.query('backlog_items', orderBy: 'sort_order');
    return rows.map(Mappers.backlogItemFromMap).toList();
  }

  Future<void> updateBacklogStatus(String id, BacklogStatus status) =>
      _db.update('backlog_items', {'status': status.name},
          where: 'id = ?', whereArgs: [id]);
}
