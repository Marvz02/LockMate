import 'package:flutter/foundation.dart';

import '../models/security_alert.dart';
import '../services/mock_data.dart';

class NotificationsProvider extends ChangeNotifier {
  late List<SecurityAlert> _alerts;

  NotificationsProvider() {
    _alerts = List.of(MockData.alerts);
  }

  List<SecurityAlert> get active =>
      _alerts.where((a) => a.status == AlertStatus.active).toList();

  List<SecurityAlert> get earlier =>
      _alerts.where((a) => a.status == AlertStatus.resolved).toList();

  int get unreadActive =>
      active.where((a) => !a.isRead).length;

  bool get hasUnread => unreadActive > 0;

  void markAllRead() {
    _alerts = _alerts
        .map((a) => a.status == AlertStatus.active ? a.copyWith(isRead: true) : a)
        .toList();
    notifyListeners();
  }

  void markRead(String id) {
    _alerts = _alerts
        .map((a) => a.id == id ? a.copyWith(isRead: true) : a)
        .toList();
    notifyListeners();
  }

  void resolve(String id) {
    _alerts = _alerts
        .map((a) =>
            a.id == id ? a.copyWith(status: AlertStatus.resolved, isRead: true) : a)
        .toList();
    notifyListeners();
  }

  void unresolve(String id) {
    _alerts = _alerts
        .map((a) => a.id == id ? a.copyWith(status: AlertStatus.active) : a)
        .toList();
    notifyListeners();
  }
}
