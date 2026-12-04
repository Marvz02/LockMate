enum LockerDoorState { closed, open }

enum LockerLockState { locked, unlocked }

class Locker {
  final String id;
  final String name;
  final String location;
  final bool isPrimary;
  final LockerLockState lockState;
  final LockerDoorState doorState;
  final String lastAccess;
  final int openAlertSeconds;

  const Locker({
    required this.id,
    required this.name,
    required this.location,
    required this.isPrimary,
    required this.lockState,
    required this.doorState,
    required this.lastAccess,
    this.openAlertSeconds = 0,
  });

  bool get isOpen => doorState == LockerDoorState.open;
  bool get isLocked => lockState == LockerLockState.locked;

  Locker copyWith({
    LockerLockState? lockState,
    LockerDoorState? doorState,
    String? lastAccess,
    int? openAlertSeconds,
  }) {
    return Locker(
      id: id,
      name: name,
      location: location,
      isPrimary: isPrimary,
      lockState: lockState ?? this.lockState,
      doorState: doorState ?? this.doorState,
      lastAccess: lastAccess ?? this.lastAccess,
      openAlertSeconds: openAlertSeconds ?? this.openAlertSeconds,
    );
  }

  String get openAlertLabel {
    final m = openAlertSeconds ~/ 60;
    final s = openAlertSeconds % 60;
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }
}
