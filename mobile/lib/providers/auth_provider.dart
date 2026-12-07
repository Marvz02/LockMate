import 'package:flutter/foundation.dart';

import '../models/faculty.dart';
import '../services/mock_data.dart';

class AuthProvider extends ChangeNotifier {
  static const int pinLength = 6;

  Faculty? _faculty;
  bool _keepSignedIn = false;
  bool _initialized = false;

  Faculty? get faculty => _faculty;
  bool get keepSignedIn => _keepSignedIn;
  bool get initialized => _initialized;
  bool get isSignedIn => _faculty != null;

  void setKeepSignedIn(bool value) {
    _keepSignedIn = value;
    notifyListeners();
  }

  bool signIn({required String emailOrId, required String pin}) {
    // Mock: accept the seeded faculty credentials with the real 6-digit PIN.
    final id = emailOrId.trim().toLowerCase();
    final matchesFaculty = id == MockData.faculty.email.toLowerCase() ||
        id == MockData.faculty.facultyId.toLowerCase() ||
        id == 'e.reyes@smcti.edu.ph' ||
        id == 'm.villanueva@smcti.edu.ph';
    if (!matchesFaculty || pin != MockData.faculty.pin) return false;
    _faculty = MockData.faculty;
    _initialized = true;
    notifyListeners();
    return true;
  }

  /// Simulated RFID badge tap.
  bool signInWithRfid() {
    _faculty = MockData.faculty;
    _initialized = true;
    notifyListeners();
    return true;
  }

  bool signUp({
    required String fullName,
    required String facultyId,
    required String department,
    required String pin,
  }) {
    if (fullName.isEmpty ||
        facultyId.isEmpty ||
        department.isEmpty ||
        pin.length != pinLength) {
      return false;
    }
    _faculty = Faculty(
      id: facultyId.toLowerCase(),
      fullName: fullName,
      facultyId: facultyId,
      department: department,
      email: '${facultyId.toLowerCase()}@smcti.edu.ph',
      rfidId: 'ID-NEW',
      pin: pin,
      assignedLockers: const ['LKR-014'],
    );
    _initialized = true;
    notifyListeners();
    return true;
  }

  void updatePin(String newPin) {
    if (_faculty == null || newPin.length != pinLength) return;
    _faculty = Faculty(
      id: _faculty!.id,
      fullName: _faculty!.fullName,
      facultyId: _faculty!.facultyId,
      department: _faculty!.department,
      email: _faculty!.email,
      rfidId: _faculty!.rfidId,
      pin: newPin,
      assignedLockers: _faculty!.assignedLockers,
    );
    notifyListeners();
  }

  void signOut() {
    _faculty = null;
    _keepSignedIn = false;
    notifyListeners();
  }
}
