enum AlertSeverity { warning, danger, info }

enum AlertStatus { active, resolved }

class SecurityAlert {
  final String id;
  final String title;
  final String detail;
  final String lockerId;
  final String timestamp;
  final AlertSeverity severity;
  final AlertStatus status;
  final bool isRead;

  const SecurityAlert({
    required this.id,
    required this.title,
    required this.detail,
    required this.lockerId,
    required this.timestamp,
    required this.severity,
    required this.status,
    this.isRead = false,
  });

  SecurityAlert copyWith({bool? isRead, AlertStatus? status}) {
    return SecurityAlert(
      id: id,
      title: title,
      detail: detail,
      lockerId: lockerId,
      timestamp: timestamp,
      severity: severity,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
    );
  }
}
