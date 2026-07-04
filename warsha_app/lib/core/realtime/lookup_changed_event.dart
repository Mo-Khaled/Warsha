class LookupChangedEvent {
  final String type;
  final String action;
  final String entityId;
  final String? parentId;
  final DateTime? occurredAtUtc;

  const LookupChangedEvent({
    required this.type,
    required this.action,
    required this.entityId,
    this.parentId,
    this.occurredAtUtc,
  });

  factory LookupChangedEvent.fromJson(Map<String, dynamic> json) {
    final occurredAt = json['occurredAtUtc'] as String?;

    return LookupChangedEvent(
      type: json['type'] as String? ?? '',
      action: json['action'] as String? ?? '',
      entityId: json['entityId'] as String? ?? '',
      parentId: json['parentId'] as String?,
      occurredAtUtc: occurredAt == null ? null : DateTime.tryParse(occurredAt),
    );
  }
}
