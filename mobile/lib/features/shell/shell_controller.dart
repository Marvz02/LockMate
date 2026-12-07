import 'package:flutter/foundation.dart';

import '../../widgets/bottom_nav.dart';

enum LockerTabFilter { all, available, occupied, locked }

/// Holds the active bottom-tab index so tab switches keep screen state.
class ShellController extends ChangeNotifier {
  int _index = 0;
  LockerTabFilter _lockerFilter = LockerTabFilter.all;

  int get index => _index;
  AppNavTab get tab => AppNavTabX.fromIndex(_index);
  LockerTabFilter get lockerFilter => _lockerFilter;

  void goTo(AppNavTab tab) => goToIndex(tab.index);

  void goToLockersWithFilter(LockerTabFilter filter) {
    _lockerFilter = filter;
    _index = AppNavTab.lockers.index;
    notifyListeners();
  }

  void setLockerFilter(LockerTabFilter filter) {
    if (_lockerFilter == filter) return;
    _lockerFilter = filter;
    notifyListeners();
  }

  void goToIndex(int i) {
    if (i < 0 || i > 4 || _index == i) return;
    _index = i;
    notifyListeners();
  }

  /// Set without notification (used to sync a pushed route's initial tab).
  void syncIndex(int i) {
    if (i < 0 || i > 4) return;
    _index = i;
  }
}
