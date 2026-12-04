enum LogEventType { unlocked, doorAlert, denied }

class AccessLogEvent {
  final String id;
  final String lockerId;
  final String title;
  final String detail;
  final String timestamp;
  final String dayGroup;
  final LogEventType type;

  const AccessLogEvent({
    required this.id,
    required this.lockerId,
    required this.title,
    required this.detail,
    required this.timestamp,
    required this.dayGroup,
    required this.type,
  });
}
