import 'package:flutter/foundation.dart';

import '../models/locker.dart';
import '../services/mock_data.dart';

class LockerProvider extends ChangeNotifier {
  late List<Locker> _lockers;
  String _selectedId = 'F-108';
  bool _bannerDismissed = false;
  String _enteredPin = '';

  LockerProvider() {
    _lockers = List.of(MockData.lockers);
  }

  List<Locker> get lockers => List.unmodifiable(_lockers);
  bool get bannerDismissed => _bannerDismissed;
  String get enteredPin => _enteredPin;

  Locker get selected =>
      _lockers.firstWhere((l) => l.id == _selectedId, orElse: () => _lockers.first);

  Locker? get openLocker {
    for (final l in _lockers) {
      if (l.isOpen) return l;
    }
    return null;
  }

  int get openLockerCount => _lockers.where((l) => l.isOpen).length;

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  void dismissBanner() {
    _bannerDismissed = true;
    notifyListeners();
  }

  void showBanner() {
    _bannerDismissed = false;
    notifyListeners();
  }

  void appendPin(String digit) {
    if (_enteredPin.length >= 4) return;
    _enteredPin += digit;
    notifyListeners();
  }

  void backspacePin() {
    if (_enteredPin.isEmpty) return;
    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    notifyListeners();
  }

  void clearPin() {
    _enteredPin = '';
    notifyListeners();
  }

  bool verifyPin(String expected) => _enteredPin == expected;

  void unlockSelected({required String method}) {
    final idx = _lockers.indexWhere((l) => l.id == _selectedId);
    if (idx < 0) return;
    _lockers[idx] = _lockers[idx].copyWith(
      lockState: LockerLockState.unlocked,
      doorState: LockerDoorState.closed,
      lastAccess: _nowLabel(),
    );
    _enteredPin = '';
    notifyListeners();
  }

  void lockSelected() {
    final idx = _lockers.indexWhere((l) => l.id == _selectedId);
    if (idx < 0) return;
    _lockers[idx] = _lockers[idx].copyWith(
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
    );
    notifyListeners();
  }

  void closeDoor(String lockerId) {
    final idx = _lockers.indexWhere((l) => l.id == lockerId);
    if (idx < 0) return;
    _lockers[idx] = _lockers[idx].copyWith(
      doorState: LockerDoorState.closed,
      openAlertSeconds: 0,
    );
    _bannerDismissed = false;
    notifyListeners();
  }

  String _nowLabel() {
    final now = DateTime.now();
    var h = now.hour;
    final m = now.minute.toString().padLeft(2, '0');
    final ampm = h >= 12 ? 'PM' : 'AM';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$m $ampm';
  }
}
