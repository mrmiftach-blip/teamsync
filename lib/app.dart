import 'package:flutter/material.dart';

import 'core/app_scope.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'data/database/app_database.dart';
import 'data/repositories/teamsync_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/backlog_viewmodel.dart';
import 'viewmodels/kendala_viewmodel.dart';
import 'viewmodels/notification_viewmodel.dart';
import 'viewmodels/org_viewmodel.dart';
import 'viewmodels/report_viewmodel.dart';
import 'viewmodels/shell_viewmodel.dart';

/// Semua dependensi aplikasi: database → repository → ViewModel.
class AppDependencies {
  AppDependencies(this.repository)
      : notif = NotificationViewModel(repository),
        shell = ShellViewModel() {
    auth = AuthViewModel(repository);
    reports = ReportViewModel(repository, notif);
    kendala = KendalaViewModel(repository, notif);
    org = OrgViewModel(repository);
    backlog = BacklogViewModel(repository);
  }

  final TeamSyncRepository repository;
  final NotificationViewModel notif;
  final ShellViewModel shell;
  late final AuthViewModel auth;
  late final ReportViewModel reports;
  late final KendalaViewModel kendala;
  late final OrgViewModel org;
  late final BacklogViewModel backlog;

  static Future<AppDependencies> create() async {
    final db = await AppDatabase.open();
    final deps = AppDependencies(TeamSyncRepository(db));
    await deps.loadAll();
    return deps;
  }

  Future<void> loadAll() => Future.wait([
        notif.load(),
        reports.load(),
        kendala.load(),
        org.load(),
        backlog.load(),
      ]);

  void dispose() {
    notif.dispose();
    auth.dispose();
    reports.dispose();
    kendala.dispose();
    org.dispose();
    backlog.dispose();
    shell.dispose();
  }
}

class TeamSyncApp extends StatefulWidget {
  const TeamSyncApp({super.key});

  @override
  State<TeamSyncApp> createState() => _TeamSyncAppState();
}

class _TeamSyncAppState extends State<TeamSyncApp> {
  late Future<AppDependencies> _boot = AppDependencies.create();
  AppDependencies? _deps;

  @override
  void dispose() {
    _deps?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDependencies>(
      future: _boot,
      builder: (context, snap) {
        if (snap.hasError) {
          return _BootScreen(
            error: '${snap.error}',
            onRetry: () => setState(() => _boot = AppDependencies.create()),
          );
        }
        if (!snap.hasData) return const _BootScreen();

        final d = _deps = snap.data!;
        return AppScope(
          repository: d.repository,
          reloadAll: d.loadAll,
          auth: d.auth,
          reports: d.reports,
          kendala: d.kendala,
          notif: d.notif,
          org: d.org,
          backlog: d.backlog,
          shell: d.shell,
          child: MaterialApp(
            title: 'TeamSync',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            initialRoute: Routes.login,
            onGenerateRoute: Routes.onGenerate,
          ),
        );
      },
    );
  }
}

/// Layar pembuka saat database dibuka / jika gagal dibuka.
class _BootScreen extends StatelessWidget {
  const _BootScreen({this.error, this.onRetry});

  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: const Text('TS',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 16),
                const Text('TeamSync',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                if (error == null) ...[
                  const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5)),
                  const SizedBox(height: 12),
                  const Text('Menyiapkan database…',
                      style: TextStyle(color: AppColors.muted)),
                ] else ...[
                  const Text('Database gagal dibuka',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger)),
                  const SizedBox(height: 6),
                  Text(error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(160, 46)),
                    onPressed: onRetry,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
