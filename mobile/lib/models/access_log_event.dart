enum LogEventType { unlocked, doorAlert, denied }

enum LogMethod { rfid, pin, sensor }

class AccessLogEvent {
  final String id;
  final String lockerId;
  final String title;
  final String detail;
  final String timestamp;
  final String dayGroup;
  final LogEventType type;
  final String facultyName;
  final LogMethod method;

  const AccessLogEvent({
    required this.id,
    required this.lockerId,
    required this.title,
    required this.detail,
    required this.timestamp,
    required this.dayGroup,
    required this.type,
    required this.facultyName,
    required this.method,
  });

  LogStatus get status => switch (type) {
        LogEventType.unlocked => LogStatus.success,
        LogEventType.doorAlert => LogStatus.alert,
        LogEventType.denied => LogStatus.blocked,
      };

  String get methodLabel => switch (method) {
        LogMethod.rfid => 'RFID',
        LogMethod.pin => 'PIN',
        LogMethod.sensor => 'Door Sensor',
      };
}

enum LogStatus { success, alert, blocked }
