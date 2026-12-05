import 'package:flutter/foundation.dart';

import '../models/faculty.dart';
import '../services/mock_data.dart';

class AuthProvider extends ChangeNotifier {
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

  bool signIn({required String emailOrId, required String password}) {
    // Mock: accept the seeded faculty credentials or any non-empty input
    final id = emailOrId.trim().toLowerCase();
    final matchesFaculty = id == MockData.faculty.email.toLowerCase() ||
        id == MockData.faculty.facultyId.toLowerCase() ||
        id == 'm.villanueva@smcti.edu.ph';
    if (!matchesFaculty || password.isEmpty) return false;
    _faculty = MockData.faculty;
    _initialized = true;
    notifyListeners();
    return true;
  }

  bool signUp({
    required String fullName,
    required String facultyId,
    required String department,
    required String email,
    required String rfid,
    required String pin,
    required String password,
  }) {
    if (fullName.isEmpty ||
        facultyId.isEmpty ||
        email.isEmpty ||
        rfid.isEmpty ||
        pin.length != 4 ||
        password.isEmpty) {
      return false;
    }
    _faculty = Faculty(
      id: facultyId.toLowerCase(),
      fullName: fullName,
      facultyId: facultyId,
      department: department,
      email: email,
      rfidId: rfid,
      pin: pin,
      assignedLockers: const ['LKR-001'],
    );
    _initialized = true;
    notifyListeners();
    return true;
  }

  void updatePin(String newPin) {
    if (_faculty == null || newPin.length != 4) return;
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
