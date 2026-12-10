import 'package:flutter/material.dart';

import '../views/backlog/backlog_view.dart';
import '../views/coming_soon/coming_soon_view.dart';
import '../views/login/login_view.dart';
import '../views/report/report_detail_view.dart';
import '../views/report/report_form_view.dart';
import '../views/shell/home_shell.dart';
import '../views/struktur/struktur_view.dart';

/// Argumen untuk form laporan (buat baru / lanjutkan draft / dari struktur).
class ReportFormArgs {
  const ReportFormArgs({this.draftId, this.deptId});
  final String? draftId;
  final String? deptId;
}

class Routes {
  static const login = '/login';
  static const home = '/home';
  static const reportDetail = '/laporan/detail';
  static const reportForm = '/laporan/form';
  static const struktur = '/struktur';
  static const comingSoon = '/segera';
  static const backlog = '/backlog';

  static Route<dynamic> onGenerate(RouteSettings s) {
    switch (s.name) {
      case login:
        return _page(s, const LoginView());
      case home:
        return _page(s, const HomeShell());
      case reportDetail:
        return _page(s, ReportDetailView(reportId: s.arguments as String));
      case reportForm:
        final args = s.arguments is ReportFormArgs
            ? s.arguments as ReportFormArgs
            : const ReportFormArgs();
        return _page(s, ReportFormView(args: args));
      case struktur:
        return _page(s, const StrukturView());
      case backlog:
        return _page(s, const BacklogView());
      case comingSoon:
        return _page(
          s,
          ComingSoonView(title: (s.arguments as String?) ?? 'Fitur'),
        );
      default:
        return _page(s, const LoginView());
    }
  }

  static MaterialPageRoute _page(RouteSettings s, Widget child) =>
      MaterialPageRoute(settings: s, builder: (_) => child);

  /// Buka halaman "segera hadir" untuk menu yang belum dikembangkan.
  static void openSoon(BuildContext context, String title) =>
      Navigator.pushNamed(context, comingSoon, arguments: title);
}
