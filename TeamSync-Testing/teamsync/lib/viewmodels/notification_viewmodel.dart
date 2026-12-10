import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repositories/teamsync_repository.dart';

class NotificationViewModel extends ChangeNotifier {
  NotificationViewModel(this._repo);

  final TeamSyncRepository _repo;
  final List<AppNotification> _items = [];
  bool unreadOnly = true;

  Future<void> load() async {
    _items
      ..clear()
      ..addAll(await _repo.notifications());
    notifyListeners();
  }

  int get unreadCount => _items.where((n) => n.unread).length;

  List<AppNotification> get items {
    final list =
        unreadOnly ? _items.where((n) => n.unread).toList() : [..._items];
    list.sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  void setUnreadOnly(bool v) {
    unreadOnly = v;
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    for (final n in _items) {
      if (n.id == id) n.unread = false;
    }
    notifyListeners();
    await _repo.markNotificationRead(id);
  }

  Future<void> markAllRead() async {
    for (final n in _items) {
      n.unread = false;
    }
    notifyListeners();
    await _repo.markAllNotificationsRead();
  }

  Future<void> push({
    required NotifType type,
    required String title,
    required String subtitle,
    String? reportId,
  }) async {
    final n = AppNotification(
      id: 'N-${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      title: title,
      subtitle: subtitle,
      time: DateTime.now(),
      reportId: reportId,
    );
    _items.add(n);
    notifyListeners();
    await _repo.addNotification(n);
  }
}
