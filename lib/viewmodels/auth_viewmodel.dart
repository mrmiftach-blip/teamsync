import 'package:flutter/foundation.dart';

import '../data/dummy_repository.dart';
import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';

/// Login dibuat sederhana: pilih peran (1 ketukan) → email & password
/// contoh terisi otomatis → tekan Masuk. Kredensial dicek ke tabel `users`.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo);

  final TeamSyncRepository _repo;

  UserRole selectedRole = UserRole.pimpinan;
  String email = DummyRepository.userFor(UserRole.pimpinan).email;
  String password = DummyRepository.demoPassword;
  bool rememberMe = true;
  bool isLoading = false;
  String? error;
  AppUser? currentUser;

  Future<void> selectRole(UserRole role) async {
    selectedRole = role;
    final u = await _repo.userByRole(role);
    email = u?.email ?? DummyRepository.userFor(role).email;
    password = DummyRepository.demoPassword;
    error = null;
    notifyListeners();
  }

  void setEmail(String v) {
    email = v;
    if (error != null) {
      error = null;
      notifyListeners();
    }
  }

  void setPassword(String v) {
    password = v;
    if (error != null) {
      error = null;
      notifyListeners();
    }
  }

  void toggleRemember(bool v) {
    rememberMe = v;
    notifyListeners();
  }

  String? validate() {
    if (!email.contains('@') || !email.contains('.')) {
      return 'Format email belum benar.';
    }
    if (password.length < 4) return 'Password minimal 4 karakter.';
    return null;
  }

  Future<bool> login() async {
    final msg = validate();
    if (msg != null) {
      error = msg;
      notifyListeners();
      return false;
    }
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final user = await _repo.login(email, password);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (user == null) {
        error = 'Email atau password salah.';
        return false;
      }
      currentUser = user;
      selectedRole = user.role;
      return true;
    } catch (e) {
      error = 'Gagal membuka database: $e';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}
