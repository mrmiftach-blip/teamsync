import 'package:flutter/material.dart';

import '../core/theme.dart';

// ---------------------------------------------------------------- Peran user
enum UserRole { staf, manajer, pimpinan }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.staf => 'Staf',
        UserRole.manajer => 'Manajer',
        UserRole.pimpinan => 'Pimpinan',
      };

  String get description => switch (this) {
        UserRole.staf => 'Kirim laporan & balas komentar',
        UserRole.manajer => 'Pantau unit & beri arahan',
        UserRole.pimpinan => 'Ringkasan lintas departemen',
      };

  IconData get icon => switch (this) {
        UserRole.staf => Icons.person_outline,
        UserRole.manajer => Icons.supervisor_account_outlined,
        UserRole.pimpinan => Icons.workspace_premium_outlined,
      };
}

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    required this.scopeDeptIds,
  });

  final String name;
  final String email;
  final UserRole role;

  /// Lingkup akses: hanya unit yang menjadi tanggung jawab user.
  final Set<String> scopeDeptIds;
}

// ---------------------------------------------------------------- Status
enum ReportStatus { draft, review, tindakLanjut, selesai }

extension ReportStatusX on ReportStatus {
  String get label => switch (this) {
        ReportStatus.draft => 'Draft',
        ReportStatus.review => 'Dalam review',
        ReportStatus.tindakLanjut => 'Tindak lanjut',
        ReportStatus.selesai => 'Selesai',
      };

  Color get color => switch (this) {
        ReportStatus.draft => AppColors.neutral,
        ReportStatus.review => AppColors.info,
        ReportStatus.tindakLanjut => AppColors.warning,
        ReportStatus.selesai => AppColors.success,
      };
}

enum Priority { rendah, sedang, tinggi }

extension PriorityX on Priority {
  String get label => switch (this) {
        Priority.rendah => 'Rendah',
        Priority.sedang => 'Sedang',
        Priority.tinggi => 'Tinggi',
      };

  Color get color => switch (this) {
        Priority.rendah => AppColors.success,
        Priority.sedang => AppColors.warning,
        Priority.tinggi => AppColors.danger,
      };
}

enum KendalaStage { baru, diproses, menunggu, selesai }

extension KendalaStageX on KendalaStage {
  String get label => switch (this) {
        KendalaStage.baru => 'Baru',
        KendalaStage.diproses => 'Diproses',
        KendalaStage.menunggu => 'Menunggu',
        KendalaStage.selesai => 'Selesai',
      };

  String get longLabel => switch (this) {
        KendalaStage.menunggu => 'Menunggu Tindak Lanjut',
        _ => label,
      };

  Color get color => switch (this) {
        KendalaStage.baru => AppColors.info,
        KendalaStage.diproses => AppColors.warning,
        KendalaStage.menunggu => AppColors.danger,
        KendalaStage.selesai => AppColors.success,
      };
}

enum UnitLevel { organisasi, departemen, subDepartemen, tim }

extension UnitLevelX on UnitLevel {
  String get label => switch (this) {
        UnitLevel.organisasi => 'Organisasi',
        UnitLevel.departemen => 'Departemen',
        UnitLevel.subDepartemen => 'Sub-Departemen',
        UnitLevel.tim => 'Tim Lintas Fungsi',
      };
}

// ---------------------------------------------------------------- Entitas
class Department {
  const Department({
    required this.id,
    required this.name,
    required this.level,
    this.parentId,
    this.center = 'Cost Center',
    this.head = '-',
    this.headRole = '-',
    this.summaryStatus = 'Sesuai target',
    this.valid = true,
  });

  final String id;
  final String name;
  final UnitLevel level;
  final String? parentId;
  final String center;
  final String head;
  final String headRole;
  final String summaryStatus;
  final bool valid;

  String get label => '$name · $id';
}

class Comment {
  Comment({
    required this.author,
    required this.role,
    required this.time,
    required this.text,
    this.isFollowUp = false,
  });

  final String author;
  final String role;
  final DateTime time;
  final String text;
  final bool isFollowUp;
}

class Report {
  Report({
    required this.id,
    required this.title,
    required this.deptId,
    required this.pic,
    required this.status,
    required this.priority,
    required this.category,
    required this.indicator,
    required this.target,
    required this.realisasi,
    required this.notes,
    required this.updated,
    List<Comment>? comments,
    this.relatedKendalaId,
  }) : comments = comments ?? [];

  final String id;
  String title;
  String deptId;
  String pic;
  ReportStatus status;
  Priority priority;
  String category;
  String indicator;
  double target;
  double realisasi;
  String notes;
  DateTime updated;
  final List<Comment> comments;
  String? relatedKendalaId;

  double get gap => realisasi - target;
}

class Kendala {
  Kendala({
    required this.id,
    required this.title,
    required this.deptId,
    required this.priority,
    required this.pic,
    required this.stage,
    this.relatedReportId,
    List<String>? history,
  }) : history = history ?? [];

  final String id;
  final String title;
  final String deptId;
  final Priority priority;
  final String pic;
  KendalaStage stage;
  final String? relatedReportId;
  final List<String> history;
}

enum NotifType { laporan, kendala, komentar, status }

extension NotifTypeX on NotifType {
  IconData get icon => switch (this) {
        NotifType.laporan => Icons.description_outlined,
        NotifType.kendala => Icons.report_problem_outlined,
        NotifType.komentar => Icons.forum_outlined,
        NotifType.status => Icons.sync_alt,
      };
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
    this.unread = true,
    this.reportId,
  });

  final String id;
  final NotifType type;
  final String title;
  final String subtitle;
  final DateTime time;
  bool unread;

  /// Jika terisi, notifikasi membuka detail laporan; jika tidak → papan kendala.
  final String? reportId;
}

// ================================================================ AGILE
// Product Backlog (Scrum): Sprint → User Story → Item backlog.

enum BacklogStatus { todo, inProgress, done }

extension BacklogStatusX on BacklogStatus {
  String get label => switch (this) {
        BacklogStatus.todo => 'Belum',
        BacklogStatus.inProgress => 'Sedang dikerjakan',
        BacklogStatus.done => 'Selesai',
      };

  Color get color => switch (this) {
        BacklogStatus.todo => AppColors.neutral,
        BacklogStatus.inProgress => AppColors.info,
        BacklogStatus.done => AppColors.success,
      };

  IconData get icon => switch (this) {
        BacklogStatus.todo => Icons.radio_button_unchecked,
        BacklogStatus.inProgress => Icons.timelapse,
        BacklogStatus.done => Icons.check_circle,
      };

  /// Kolom Kanban dalam istilah modul: To Do / In Progress / Done.
  String get kanban => switch (this) {
        BacklogStatus.todo => 'To Do',
        BacklogStatus.inProgress => 'In Progress',
        BacklogStatus.done => 'Done',
      };

  static BacklogStatus fromLabel(String s) => BacklogStatus.values.firstWhere(
        (v) =>
            v.label.toLowerCase() == s.toLowerCase() ||
            v.kanban.toLowerCase() == s.toLowerCase() ||
            v.name == s,
        orElse: () => BacklogStatus.todo,
      );
}

Priority priorityFromLabel(String s) => Priority.values.firstWhere(
      (p) => p.label.toLowerCase() == s.toLowerCase() || p.name == s,
      orElse: () => Priority.sedang,
    );

class Sprint {
  const Sprint({
    required this.no,
    required this.name,
    required this.goal,
    required this.dates,
  });

  final int no;
  final String name;
  final String goal;
  final String dates;
}

class UserStory {
  const UserStory({required this.id, required this.story});

  final String id;
  final String story;
}

class BacklogItem {
  BacklogItem({
    required this.id,
    required this.storyId,
    required this.item,
    required this.type,
    required this.size,
    required this.priority,
    required this.sprint,
    required this.estimate,
    required this.status,
    required this.sortOrder,
  });

  final String id;
  final String storyId;
  final String item;

  /// Jenis tugas: Fitur / Perbaikan teknis / Riset / Bug
  final String type;

  /// Kecil / Sedang / Besar
  final String size;
  final Priority priority;
  final int sprint;

  /// Perkiraan waktu (hari kerja).
  final int estimate;
  BacklogStatus status;
  final int sortOrder;
}
