enum ActivityKind {
  requestCreated,
  requestUpdated,
  requestDeleted,
  statusChanged,
  gapVerified,
  checklistUpdated,
  triageCompleted,
  systemReset,
}

class ActivityEntry {
  final String id;
  final ActivityKind kind;
  final String title;
  final String detail;
  final DateTime timestamp;

  const ActivityEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        "id": id,
        "kind": kind.name,
        "title": title,
        "detail": detail,
        "timestamp": timestamp.toIso8601String(),
      };

  factory ActivityEntry.fromMap(Map<String, dynamic> m) => ActivityEntry(
        id: m["id"] as String,
        kind: ActivityKind.values.firstWhere(
          (e) => e.name == m["kind"],
          orElse: () => ActivityKind.requestUpdated,
        ),
        title: (m["title"] as String?) ?? "Activity",
        detail: (m["detail"] as String?) ?? "",
        timestamp: DateTime.parse(m["timestamp"] as String),
      );
}
