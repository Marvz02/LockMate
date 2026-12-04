class RfidCard {
  final String badgeId;
  final String holderName;
  final bool isActive;
  final List<String> assignedLockers;

  const RfidCard({
    required this.badgeId,
    required this.holderName,
    required this.isActive,
    required this.assignedLockers,
  });

  RfidCard copyWith({bool? isActive}) {
    return RfidCard(
      badgeId: badgeId,
      holderName: holderName,
      isActive: isActive ?? this.isActive,
      assignedLockers: assignedLockers,
    );
  }
}
