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
    assignedLockers: ['F-108', 'L-012'],
  );

  static const lockers = [
    Locker(
      id: 'F-108',
      name: 'F-108 Primary',
      location: 'Faculty Lounge · 2nd Floor',
      isPrimary: true,
      lockState: LockerLockState.locked,
      doorState: LockerDoorState.closed,
      lastAccess: '08:42 AM',
    ),
    Locker(
      id: 'L-012',
      name: 'L-012 Open',
      location: 'Corridor A · 2nd Floor',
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
      lockerId: 'F-108',
      title: 'Locker Unlocked',
      detail: 'PIN · 4-digit Faculty PIN',
      timestamp: '08:42 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e2',
      lockerId: 'L-012',
      title: 'Door Left Open',
      detail: 'Door Sensor · Magnetic open',
      timestamp: '09:14 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.doorAlert,
    ),
    AccessLogEvent(
      id: 'e3',
      lockerId: 'F-108',
      title: 'Failed PIN Attempt',
      detail: 'PIN · Incorrect code',
      timestamp: '08:41 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.denied,
    ),
    AccessLogEvent(
      id: 'e4',
      lockerId: 'F-108',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '07:36 AM',
      dayGroup: 'Today · Dec 3',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e5',
      lockerId: 'L-012',
      title: 'Locker Unlocked',
      detail: 'RFID · ID-8842',
      timestamp: '04:15 PM',
      dayGroup: 'Earlier · Dec 2',
      type: LogEventType.unlocked,
    ),
    AccessLogEvent(
      id: 'e6',
      lockerId: 'F-108',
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
      detail: 'L-012 left open · Door sensor active for 2m 15s',
      lockerId: 'L-012',
      timestamp: '09:14 AM',
      severity: AlertSeverity.warning,
      status: AlertStatus.active,
    ),
    SecurityAlert(
      id: 'a2',
      title: 'Failed PIN Attempt',
      detail: 'F-108 · Incorrect PIN entered',
      lockerId: 'F-108',
      timestamp: '08:41 AM',
      severity: AlertSeverity.danger,
      status: AlertStatus.active,
    ),
    SecurityAlert(
      id: 'a3',
      title: 'Open-Door Resolved',
      detail: 'L-012 door closed by faculty member',
      lockerId: 'L-012',
      timestamp: 'Yesterday',
      severity: AlertSeverity.info,
      status: AlertStatus.resolved,
      isRead: true,
    ),
    SecurityAlert(
      id: 'a4',
      title: 'ESP32 Controller Reconnected',
      detail: 'F-108 controller back online after 40s outage',
      lockerId: 'F-108',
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
    assignedLockers: ['F-108', 'L-012'],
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
