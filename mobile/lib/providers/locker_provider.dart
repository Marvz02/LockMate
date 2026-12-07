import 'package:flutter/foundation.dart';

import '../models/locker.dart';
import '../services/mock_data.dart';

class LockerProvider extends ChangeNotifier {
  static const int pinLength = 6;

  late List<Locker> _lockers;
  String _selectedId = 'LKR-014';
  bool _bannerDismissed = false;
  String _enteredPin = '';
  bool _cardActive = MockData.rfidCard.isActive;
  bool _alertTimerOn = true;
  int _alertTimerSeconds = 60;
  bool _controllerOnline = true;

  LockerProvider() {
    _lockers = List.of(MockData.lockers);
  }

  List<Locker> get lockers => List.unmodifiable(_lockers);
  bool get bannerDismissed => _bannerDismissed;
  String get enteredPin => _enteredPin;
  bool get cardActive => _cardActive;
  bool get alertTimerOn => _alertTimerOn;
  int get alertTimerSeconds => _alertTimerSeconds;
  bool get controllerOnline => _controllerOnline;

  Locker get selected =>
      _lockers.firstWhere((l) => l.id == _selectedId, orElse: () => _lockers.first);

  Locker? byId(String id) {
    for (final l in _lockers) {
      if (l.id == id) return l;
    }
    return null;
  }

  Locker? get openLocker {
    for (final l in _lockers) {
      if (l.isOpen) return l;
    }
    return null;
  }

  int get openLockerCount => _lockers.where((l) => l.isOpen).length;

  // 3-column dashboard summary.
  int get availableCount => _lockers.where((l) => !l.isLocked).length;
  int get occupiedCount => _lockers.where((l) => l.isOccupied).length;
  int get lockedCount => _lockers.where((l) => l.isLocked).length;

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

  void toggleController() {
    _controllerOnline = !_controllerOnline;
    notifyListeners();
  }

  void deactivateCard() {
    _cardActive = false;
    notifyListeners();
  }

  void setAlertTimerOn(bool value) {
    _alertTimerOn = value;
    notifyListeners();
  }

  void setAlertTimerSeconds(int seconds) {
    _alertTimerSeconds = seconds;
    notifyListeners();
  }

  void appendPin(String digit) {
    if (_enteredPin.length >= pinLength) return;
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
    _unlockById(_selectedId);
    _enteredPin = '';
    notifyListeners();
  }

  void lockSelected() {
    _lockById(_selectedId);
    notifyListeners();
  }

  /// Lock/unlock an arbitrary locker from the management list.
  void toggleLock(String lockerId) {
    final locker = byId(lockerId);
    if (locker == null) return;
    if (locker.isLocked) {
      _unlockById(lockerId);
    } else {
      _lockById(lockerId);
    }
    notifyListeners();
  }

  void _unlockById(String id) {
    final idx = _lockers.indexWhere((l) => l.id == id);
    if (idx < 0) return;
    _lockers[idx] = _lockers[idx].copyWith(
      lockState: LockerLockState.unlocked,
      doorState: LockerDoorState.closed,
      lastAccess: _nowLabel(),
    );
  }

  void _lockById(String id) {
    final idx = _lockers.indexWhere((l) => l.id == id);
    if (idx < 0) return;
    _lockers[idx] = _lockers[idx].copyWith(
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
    );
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

  String get currentTimeLabel => _nowLabel();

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
