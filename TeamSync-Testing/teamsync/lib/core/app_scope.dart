import 'package:flutter/widgets.dart';

import '../data/repositories/teamsync_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/backlog_viewmodel.dart';
import '../viewmodels/kendala_viewmodel.dart';
import '../viewmodels/notification_viewmodel.dart';
import '../viewmodels/org_viewmodel.dart';
import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/shell_viewmodel.dart';

/// Penyedia repository & ViewModel untuk seluruh aplikasi
/// (tanpa package state-management eksternal).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.repository,
    required this.reloadAll,
    required this.auth,
    required this.reports,
    required this.kendala,
    required this.notif,
    required this.org,
    required this.backlog,
    required this.shell,
    required super.child,
  });

  final TeamSyncRepository repository;

  /// Muat ulang semua ViewModel dari database.
  final Future<void> Function() reloadAll;

  final AuthViewModel auth;
  final ReportViewModel reports;
  final KendalaViewModel kendala;
  final NotificationViewModel notif;
  final OrgViewModel org;
  final BacklogViewModel backlog;
  final ShellViewModel shell;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
