import '../models/access_log_event.dart';
import '../models/faculty.dart';
import '../models/locker.dart';
import '../models/rfid_card.dart';
import '../models/security_alert.dart';

class MockData {
  static const faculty = Faculty(
    id: 'f-0412',
    fullName: 'Dr. Elena Reyes',
    facultyId: 'SMCTI-FAC-0412',
    department: 'College of Computing',
    email: 'e.reyes@smcti.edu.ph',
    rfidId: 'ID-8842',
    pin: '482109',
    assignedLockers: ['LKR-014'],
  );

  static const lockers = [
    Locker(
      id: 'LKR-014',
      name: 'LKR-014',
      location: 'Main Building · 2F',
      isPrimary: true,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
      lastAccess: '08:42 AM',
      assignedTo: 'Dr. Elena Reyes',
    ),
    Locker(
      id: 'LKR-002',
      name: 'LKR-002',
      location: 'Science Building · 1F',
      isPrimary: false,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.open,
      lastAccess: '07:58 AM',
      openAlertSeconds: 135,
      assignedTo: 'Dr. Elena Reyes',
    ),
    Locker(
      id: 'LKR-007',
      name: 'LKR-007',
      location: 'Main Building · 1F',
      isPrimary: false,
      lockState: LockerLockState.unlocked,
      doorState: LockerDoorState.closed,
      lastAccess: 'Yesterday',
    ),
    Locker(
      id: 'LKR-021',
      name: 'LKR-021',
      location: 'Library Annex · 3F',
      isPrimary: false,
      lockState: LockerLockState.unlocked,
      doorState: LockerDoorState.closed,
      lastAccess: 'Yesterday',
    ),
    Locker(
      id: 'LKR-033',
      name: 'LKR-033',
      location: 'Science Building · 2F',
      isPrimary: false,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
      lastAccess: '09:05 AM',
      assignedTo: 'Prof. Ana Santos',
    ),
    Locker(
      id: 'LKR-041',
      name: 'LKR-041',
      location: 'Main Building · 3F',
      isPrimary: false,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
      lastAccess: '08:17 AM',
      assignedTo: 'Prof. Luis Tan',
    ),
  ];

  static const accessLogs = [
    AccessLogEvent(
      id: 'e1',
      lockerId: 'LKR-014',
      title: 'Locker Unlocked',
      detail: 'PIN · 6-digit Faculty PIN',
      timestamp: '08:42 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.pin,
    ),
    AccessLogEvent(
      id: 'e2',
      lockerId: 'LKR-002',
      title: 'Door Left Open',
      detail: 'Door Sensor · Magnetic open',
      timestamp: '09:14 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.doorAlert,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.sensor,
    ),
    AccessLogEvent(
      id: 'e3',
      lockerId: 'LKR-014',
      title: 'Failed PIN Attempt',
      detail: 'PIN · Incorrect code',
      timestamp: '08:41 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.denied,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.pin,
    ),
    AccessLogEvent(
      id: 'e4',
      lockerId: 'LKR-014',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '07:36 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.rfid,
    ),
    AccessLogEvent(
      id: 'e5',
      lockerId: 'LKR-033',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '04:15 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.unlocked,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.rfid,
    ),
    AccessLogEvent(
      id: 'e6',
      lockerId: 'LKR-014',
      title: 'Door Closed',
      detail: 'Door Sensor · Magnetic closed',
      timestamp: '04:02 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.doorAlert,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.sensor,
    ),
    AccessLogEvent(
      id: 'e7',
      lockerId: 'LKR-041',
      title: 'Locker Unlocked',
      detail: 'PIN · 6-digit Faculty PIN',
      timestamp: '02:48 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.unlocked,
      facultyName: 'Dr. Elena Reyes',
      method: LogMethod.pin,
    ),
  ];

  static const alerts = [
    SecurityAlert(
      id: 'a1',
      title: 'Door Ajar Warning',
      detail: 'LKR-002 left open · Door sensor active for 2m 15s',
      lockerId: 'LKR-002',
      timestamp: '09:14 AM',
      severity: AlertSeverity.warning,
      status: AlertStatus.active,
      category: AlertCategory.doorAjar,
    ),
    SecurityAlert(
      id: 'a2',
      title: 'Failed PIN Retry Limit',
      detail: 'LKR-014 · 3 incorrect PIN attempts within 1 minute',
      lockerId: 'LKR-014',
      timestamp: '08:41 AM',
      severity: AlertSeverity.danger,
      status: AlertStatus.active,
      category: AlertCategory.failedPin,
    ),
    SecurityAlert(
      id: 'a3',
      title: 'Firmware Sync Update',
      detail: 'LKR-014 controller updated to firmware v2.4.1',
      lockerId: 'LKR-014',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.active,
      isRead: true,
      category: AlertCategory.firmware,
    ),
    SecurityAlert(
      id: 'a4',
      title: 'RFID Badge Renewal',
      detail: 'ID-8842-SMCTI expires Dec 31 · Renew at the IT office',
      lockerId: 'LKR-014',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.resolved,
      isRead: true,
      category: AlertCategory.rfidRenewal,
    ),
    SecurityAlert(
      id: 'a5',
      title: 'Door Ajar Resolved',
      detail: 'LKR-014 door closed by faculty member',
      lockerId: 'LKR-014',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.resolved,
      isRead: true,
      category: AlertCategory.doorAjar,
    ),
  ];

  static const rfidCard = RfidCard(
    badgeId: 'ID-8842-SMCTI',
    holderName: 'Dr. Elena Reyes',
    isActive: true,
    assignedLockers: ['LKR-014'],
  );

  static const departments = [
    'College of Computing',
    'Senior High School Department',
    'Junior High School Department',
    'College of Engineering',
    'College of Education',
    'College of Business',
    'General Education',
  ];

  /// Compact 7-day access counts for the dashboard bar chart.
  static const weeklyAccess = [4, 6, 3, 7, 5, 2, 6];
  static const weeklyLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
}
