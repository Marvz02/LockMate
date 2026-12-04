class Faculty {
  final String id;
  final String fullName;
  final String facultyId;
  final String department;
  final String email;
  final String rfidId;
  final String pin;
  final List<String> assignedLockers;

  const Faculty({
    required this.id,
    required this.fullName,
    required this.facultyId,
    required this.department,
    required this.email,
    required this.rfidId,
    required this.pin,
    required this.assignedLockers,
  });

  String get initials {
    final parts = fullName
        .replaceAll('Prof. ', '')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return (parts.first[0] + parts.last[0]).toUpperCase();
    }
    return parts.isNotEmpty ? parts.first[0].toUpperCase() : '?';
  }

  String get greetingName => fullName;
}
