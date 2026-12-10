import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/security.dart';
import '../dummy_repository.dart';
import '../models.dart';

/// Database lokal SQLite untuk TeamSync.
///
/// Skema (10 tabel):
///   users              — akun & peran, lingkup akses (scope)
///   departments        — hierarki unit kerja (Organisasi → Dept → Sub → Tim)
///   reports            — laporan kinerja + 4 tag wajib
///   comments           — thread komentar asinkron per laporan
///   kendala            — kartu papan kendala
///   kendala_history    — riwayat perubahan status kendala
///   notifications      — notifikasi per aktivitas
///   sprints            — sprint Scrum (2 minggu)            ┐
///   user_stories       — user story produk                   ├ Product Backlog
///   backlog_items      — item kerja per story & sprint       ┘
///
/// Versi:
///   v1 — 7 tabel data aplikasi (password teks biasa)
///   v2 — + Product Backlog, password di-hash SHA-256
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const _name = 'teamsync.db';
  static const _version = 2;
  static const backlogAsset = 'assets/data/product_backlog.json';

  /// Buka database aplikasi.
  ///
  /// [path] dan [singleInstance] hanya untuk testing: test memakai
  /// `inMemoryDatabasePath` + `singleInstance: false` agar setiap test
  /// mendapat database baru yang bersih. Aplikasi cukup memanggil `open()`.
  static Future<AppDatabase> open({
    String? path,
    bool singleInstance = true,
  }) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), _name);
    final db = await openDatabase(
      dbPath,
      singleInstance: singleInstance,
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createSchema(db);
        await _createBacklogSchema(db);
        await seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Migrasi v1 → v2: tambah tabel backlog & hash password lama.
          await _createBacklogSchema(db);
          await seedBacklog(db);
          final users = await db.query('users', columns: ['email', 'password']);
          for (final u in users) {
            await db.update(
              'users',
              {'password': hashPassword(u['password'] as String)},
              where: 'email = ?',
              whereArgs: [u['email']],
            );
          }
        }
      },
    );
    return AppDatabase._(db);
  }

  // ------------------------------------------------------------------ Skema
  static Future<void> _createSchema(DatabaseExecutor db) async {
    final b = db.batch();
    b.execute('''
      CREATE TABLE users (
        email      TEXT PRIMARY KEY,
        name       TEXT NOT NULL,
        role       TEXT NOT NULL CHECK (role IN ('staf','manajer','pimpinan')),
        password   TEXT NOT NULL,
        scope      TEXT NOT NULL            -- daftar Department ID dipisah koma
      )''');
    b.execute('''
      CREATE TABLE departments (
        id             TEXT PRIMARY KEY,
        name           TEXT NOT NULL,
        level          TEXT NOT NULL,
        parent_id      TEXT REFERENCES departments(id),
        center         TEXT NOT NULL,
        head           TEXT NOT NULL,
        head_role      TEXT NOT NULL,
        summary_status TEXT NOT NULL,
        valid          INTEGER NOT NULL DEFAULT 1
      )''');
    b.execute('''
      CREATE TABLE reports (
        id                 TEXT PRIMARY KEY,
        title              TEXT NOT NULL,
        dept_id            TEXT NOT NULL REFERENCES departments(id),
        pic                TEXT NOT NULL,
        status             TEXT NOT NULL,
        priority           TEXT NOT NULL,
        category           TEXT NOT NULL,
        indicator          TEXT NOT NULL,
        target             REAL NOT NULL,
        realisasi          REAL NOT NULL,
        notes              TEXT NOT NULL DEFAULT '',
        updated_at         INTEGER NOT NULL,
        related_kendala_id TEXT
      )''');
    b.execute('''
      CREATE TABLE comments (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        report_id   TEXT NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
        author      TEXT NOT NULL,
        role        TEXT NOT NULL,
        created_at  INTEGER NOT NULL,
        text        TEXT NOT NULL,
        is_followup INTEGER NOT NULL DEFAULT 0
      )''');
    b.execute('''
      CREATE TABLE kendala (
        id                TEXT PRIMARY KEY,
        title             TEXT NOT NULL,
        dept_id           TEXT NOT NULL REFERENCES departments(id),
        priority          TEXT NOT NULL,
        pic               TEXT NOT NULL,
        stage             TEXT NOT NULL,
        related_report_id TEXT
      )''');
    b.execute('''
      CREATE TABLE kendala_history (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        kendala_id TEXT NOT NULL REFERENCES kendala(id) ON DELETE CASCADE,
        entry      TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )''');
    b.execute('''
      CREATE TABLE notifications (
        id         TEXT PRIMARY KEY,
        type       TEXT NOT NULL,
        title      TEXT NOT NULL,
        subtitle   TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        unread     INTEGER NOT NULL DEFAULT 1,
        report_id  TEXT
      )''');
    b.execute('CREATE INDEX idx_reports_dept ON reports(dept_id)');
    b.execute('CREATE INDEX idx_comments_report ON comments(report_id)');
    b.execute('CREATE INDEX idx_kendala_dept ON kendala(dept_id)');
    await b.commit(noResult: true);
  }

  static Future<void> _createBacklogSchema(DatabaseExecutor db) async {
    final b = db.batch();
    b.execute('''
      CREATE TABLE sprints (
        no    INTEGER PRIMARY KEY,
        name  TEXT NOT NULL,
        goal  TEXT NOT NULL,
        dates TEXT NOT NULL
      )''');
    b.execute('''
      CREATE TABLE user_stories (
        id    TEXT PRIMARY KEY,
        story TEXT NOT NULL
      )''');
    b.execute('''
      CREATE TABLE backlog_items (
        id         TEXT PRIMARY KEY,
        story_id   TEXT NOT NULL REFERENCES user_stories(id) ON DELETE CASCADE,
        item       TEXT NOT NULL,
        type       TEXT NOT NULL DEFAULT 'Fitur',  -- Fitur/Perbaikan teknis/Riset/Bug
        size       TEXT NOT NULL CHECK (size IN ('Kecil','Sedang','Besar')),
        priority   TEXT NOT NULL,
        sprint     INTEGER NOT NULL REFERENCES sprints(no),
        estimate   INTEGER NOT NULL,          -- perkiraan waktu (hari)
        status     TEXT NOT NULL,             -- todo / inProgress / done
        sort_order INTEGER NOT NULL
      )''');
    b.execute('CREATE INDEX idx_backlog_sprint ON backlog_items(sprint)');
    await b.commit(noResult: true);
  }

  // ------------------------------------------------------------------ Seed
  /// Isi data contoh (dipakai saat instalasi pertama & "Reset data contoh").
  static Future<void> seed(DatabaseExecutor db) async {
    final b = db.batch();

    for (final role in UserRole.values) {
      final u = DummyRepository.userFor(role);
      b.insert('users', {
        'email': u.email,
        'name': u.name,
        'role': role.name,
        'password': hashPassword(DummyRepository.demoPassword),
        'scope': u.scopeDeptIds.join(','),
      });
    }
    for (final d in DummyRepository.departments()) {
      b.insert('departments', Mappers.departmentToMap(d));
    }
    for (final r in DummyRepository.reports()) {
      b.insert('reports', Mappers.reportToMap(r));
      for (final c in r.comments) {
        b.insert('comments', Mappers.commentToMap(r.id, c));
      }
    }
    for (final k in DummyRepository.kendala()) {
      b.insert('kendala', Mappers.kendalaToMap(k));
    }
    for (final n in DummyRepository.notifications()) {
      b.insert('notifications', Mappers.notificationToMap(n));
    }
    await b.commit(noResult: true);
    await seedBacklog(db);
  }

  /// Isi Product Backlog dari assets/data/product_backlog.json.
  static Future<void> seedBacklog(DatabaseExecutor db) async {
    final raw = await rootBundle.loadString(backlogAsset);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final b = db.batch();
    for (final sp in json['sprints'] as List) {
      b.insert('sprints', {
        'no': sp['no'],
        'name': sp['name'],
        'goal': sp['goal'],
        'dates': sp['dates'],
      });
    }
    var order = 0;
    for (final st in json['stories'] as List) {
      b.insert('user_stories', {'id': st['id'], 'story': st['story']});
      for (final it in st['items'] as List) {
        b.insert('backlog_items', {
          'id': it['id'],
          'story_id': st['id'],
          'item': it['item'],
          'type': it['type'] ?? 'Fitur',
          'size': it['size'],
          'priority': priorityFromLabel(it['priority'] as String).name,
          'sprint': it['sprint'],
          'estimate': (it['estimate'] as num).round(),
          'status': BacklogStatusX.fromLabel(it['status'] as String).name,
          'sort_order': order++,
        });
      }
    }
    await b.commit(noResult: true);
  }

  /// Hapus semua isi tabel lalu isi ulang data contoh.
  Future<void> resetToSeed() async {
    await db.transaction((txn) async {
      for (final t in [
        'backlog_items',
        'user_stories',
        'sprints',
        'kendala_history',
        'comments',
        'notifications',
        'kendala',
        'reports',
        'departments',
        'users',
      ]) {
        await txn.delete(t);
      }
      await seed(txn);
    });
  }
}

/// Konversi Model ↔ baris tabel (Map).
class Mappers {
  static T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  static DateTime _time(Object? ms) =>
      DateTime.fromMillisecondsSinceEpoch((ms as int?) ?? 0);

  // users
  static AppUser userFromMap(Map<String, Object?> m) => AppUser(
        name: m['name'] as String,
        email: m['email'] as String,
        role: _enum(UserRole.values, m['role'], UserRole.staf),
        scopeDeptIds: (m['scope'] as String)
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet(),
      );

  // departments
  static Map<String, Object?> departmentToMap(Department d) => {
        'id': d.id,
        'name': d.name,
        'level': d.level.name,
        'parent_id': d.parentId,
        'center': d.center,
        'head': d.head,
        'head_role': d.headRole,
        'summary_status': d.summaryStatus,
        'valid': d.valid ? 1 : 0,
      };

  static Department departmentFromMap(Map<String, Object?> m) => Department(
        id: m['id'] as String,
        name: m['name'] as String,
        level: _enum(UnitLevel.values, m['level'], UnitLevel.departemen),
        parentId: m['parent_id'] as String?,
        center: m['center'] as String,
        head: m['head'] as String,
        headRole: m['head_role'] as String,
        summaryStatus: m['summary_status'] as String,
        valid: (m['valid'] as int) == 1,
      );

  // reports
  static Map<String, Object?> reportToMap(Report r) => {
        'id': r.id,
        'title': r.title,
        'dept_id': r.deptId,
        'pic': r.pic,
        'status': r.status.name,
        'priority': r.priority.name,
        'category': r.category,
        'indicator': r.indicator,
        'target': r.target,
        'realisasi': r.realisasi,
        'notes': r.notes,
        'updated_at': r.updated.millisecondsSinceEpoch,
        'related_kendala_id': r.relatedKendalaId,
      };

  static Report reportFromMap(Map<String, Object?> m) => Report(
        id: m['id'] as String,
        title: m['title'] as String,
        deptId: m['dept_id'] as String,
        pic: m['pic'] as String,
        status: _enum(ReportStatus.values, m['status'], ReportStatus.draft),
        priority: _enum(Priority.values, m['priority'], Priority.sedang),
        category: m['category'] as String,
        indicator: m['indicator'] as String,
        target: (m['target'] as num).toDouble(),
        realisasi: (m['realisasi'] as num).toDouble(),
        notes: (m['notes'] as String?) ?? '',
        updated: _time(m['updated_at']),
        relatedKendalaId: m['related_kendala_id'] as String?,
      );

  // comments
  static Map<String, Object?> commentToMap(String reportId, Comment c) => {
        'report_id': reportId,
        'author': c.author,
        'role': c.role,
        'created_at': c.time.millisecondsSinceEpoch,
        'text': c.text,
        'is_followup': c.isFollowUp ? 1 : 0,
      };

  static Comment commentFromMap(Map<String, Object?> m) => Comment(
        author: m['author'] as String,
        role: m['role'] as String,
        time: _time(m['created_at']),
        text: m['text'] as String,
        isFollowUp: (m['is_followup'] as int) == 1,
      );

  // kendala
  static Map<String, Object?> kendalaToMap(Kendala k) => {
        'id': k.id,
        'title': k.title,
        'dept_id': k.deptId,
        'priority': k.priority.name,
        'pic': k.pic,
        'stage': k.stage.name,
        'related_report_id': k.relatedReportId,
      };

  static Kendala kendalaFromMap(Map<String, Object?> m,
          {List<String> history = const []}) =>
      Kendala(
        id: m['id'] as String,
        title: m['title'] as String,
        deptId: m['dept_id'] as String,
        priority: _enum(Priority.values, m['priority'], Priority.sedang),
        pic: m['pic'] as String,
        stage: _enum(KendalaStage.values, m['stage'], KendalaStage.baru),
        relatedReportId: m['related_report_id'] as String?,
        history: [...history],
      );

  // product backlog
  static Sprint sprintFromMap(Map<String, Object?> m) => Sprint(
        no: m['no'] as int,
        name: m['name'] as String,
        goal: m['goal'] as String,
        dates: m['dates'] as String,
      );

  static UserStory storyFromMap(Map<String, Object?> m) =>
      UserStory(id: m['id'] as String, story: m['story'] as String);

  static BacklogItem backlogItemFromMap(Map<String, Object?> m) => BacklogItem(
        id: m['id'] as String,
        storyId: m['story_id'] as String,
        item: m['item'] as String,
        type: (m['type'] as String?) ?? 'Fitur',
        size: m['size'] as String,
        priority: _enum(Priority.values, m['priority'], Priority.sedang),
        sprint: m['sprint'] as int,
        estimate: m['estimate'] as int,
        status: _enum(BacklogStatus.values, m['status'], BacklogStatus.todo),
        sortOrder: m['sort_order'] as int,
      );

  // notifications
  static Map<String, Object?> notificationToMap(AppNotification n) => {
        'id': n.id,
        'type': n.type.name,
        'title': n.title,
        'subtitle': n.subtitle,
        'created_at': n.time.millisecondsSinceEpoch,
        'unread': n.unread ? 1 : 0,
        'report_id': n.reportId,
      };

  static AppNotification notificationFromMap(Map<String, Object?> m) =>
      AppNotification(
        id: m['id'] as String,
        type: _enum(NotifType.values, m['type'], NotifType.status),
        title: m['title'] as String,
        subtitle: m['subtitle'] as String,
        time: _time(m['created_at']),
        unread: (m['unread'] as int) == 1,
        reportId: m['report_id'] as String?,
      );
}
