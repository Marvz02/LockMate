import '../models/access_log_event.dart';
import '../models/faculty.dart';
import '../models/locker.dart';
import '../models/rfid_card.dart';
import '../models/security_alert.dart';

class MockData {
  static const faculty = Faculty(
    id: 'f-0412',
    fullName: 'Prof. Marco Villanueva',
    facultyId: 'SMCTI-FAC-0412',
    department: 'Senior High School Department',
    email: 'm.villanueva@smcti.edu.ph',
    rfidId: 'ID-8842',
    pin: '4821',
    assignedLockers: ['LKR-001', 'LKR-002'],
  );

  static const lockers = [
    Locker(
      id: 'LKR-001',
      name: 'LKR-001',
      location: 'Main Building · 1F',
      isPrimary: true,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
      lastAccess: '08:42 AM',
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
    ),
  ];

  static const accessLogs = [
    AccessLogEvent(
      id: 'e1',
      lockerId: 'LKR-001',
      title: 'Locker Unlocked',
      detail: 'PIN · 4-digit Faculty PIN',
      timestamp: '08:42 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e2',
      lockerId: 'LKR-002',
      title: 'Door Left Open',
      detail: 'Door Sensor · Magnetic open',
      timestamp: '09:14 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.doorAlert,
    ),
    AccessLogEvent(
      id: 'e3',
      lockerId: 'LKR-001',
      title: 'Failed PIN Attempt',
      detail: 'PIN · Incorrect code',
      timestamp: '08:41 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.denied,
    ),
    AccessLogEvent(
      id: 'e4',
      lockerId: 'LKR-001',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '07:36 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e5',
      lockerId: 'LKR-002',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '04:15 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e6',
      lockerId: 'LKR-001',
      title: 'Door Closed',
      detail: 'Door Sensor · Magnetic closed',
      timestamp: '04:02 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.doorAlert,
    ),
  ];

  static const alerts = [
    SecurityAlert(
      id: 'a1',
      title: 'Open-Door Alert',
      detail: 'LKR-002 left open · Door sensor active for 2m 15s',
      lockerId: 'LKR-002',
      timestamp: '09:14 AM',
      severity: AlertSeverity.warning,
      status: AlertStatus.active,
    ),
    SecurityAlert(
      id: 'a2',
      title: 'Failed PIN Attempt',
      detail: 'LKR-001 · Incorrect PIN entered',
      lockerId: 'LKR-001',
      timestamp: '08:41 AM',
      severity: AlertSeverity.danger,
      status: AlertStatus.active,
    ),
    SecurityAlert(
      id: 'a3',
      title: 'Open-Door Resolved',
      detail: 'LKR-002 door closed by faculty member',
      lockerId: 'LKR-002',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.resolved,
      isRead: true,
    ),
    SecurityAlert(
      id: 'a4',
      title: 'ESP32 Controller Reconnected',
      detail: 'LKR-001 controller back online after 40s outage',
      lockerId: 'LKR-001',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.resolved,
      isRead: true,
    ),
  ];

  static const rfidCard = RfidCard(
    badgeId: 'ID-8842-SMCTI',
    holderName: 'Prof. Marco Villanueva',
    isActive: true,
    assignedLockers: ['LKR-001', 'LKR-002'],
  );

  static const departments = [
    'Senior High School Department',
    'Junior High School Department',
    'College of Engineering',
    'College of Education',
    'College of Business',
    'General Education',
  ];
}
