enum GuideKind { prevention, readiness, appropriateAction }

class ChecklistItem {
  final String id;
  final String label;
  final bool done;
  const ChecklistItem({required this.id, required this.label, this.done = false});

  ChecklistItem copyWith({String? label, bool? done}) =>
      ChecklistItem(id: id, label: label ?? this.label, done: done ?? this.done);

  Map<String, dynamic> toMap() => {"id": id, "label": label, "done": done};
  factory ChecklistItem.fromMap(Map<String, dynamic> m) => ChecklistItem(
        id: m["id"] as String,
        label: m["label"] as String,
        done: (m["done"] as bool?) ?? false,
      );
}

class ReadinessGuide {
  final String id;
  final String title;
  final GuideKind kind;
  final String category; // e.g., Floods, Earthquakes, Cyclones, Fires, Preparedness
  final String summary;
  final List<ChecklistItem> items;
  const ReadinessGuide({
    required this.id,
    required this.title,
    required this.kind,
    this.category = "Preparedness",
    required this.summary,
    required this.items,
  });
}
