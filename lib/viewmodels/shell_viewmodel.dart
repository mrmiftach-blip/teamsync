import 'package:flutter/foundation.dart';

/// Mengatur tab aktif pada bottom navigation.
/// 0 Beranda · 1 Laporan · 2 Kendala · 3 Notifikasi · 4 Lainnya
class ShellViewModel extends ChangeNotifier {
  static const beranda = 0;
  static const laporan = 1;
  static const kendala = 2;
  static const notifikasi = 3;
  static const lainnya = 4;

  int index = beranda;

  void go(int i) {
    if (i == index) return;
    index = i;
    notifyListeners();
  }

  void reset() {
    index = beranda;
    notifyListeners();
  }
}
