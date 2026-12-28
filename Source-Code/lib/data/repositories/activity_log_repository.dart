import "../storage_service.dart";
import "../../models/activity_entry.dart";

/// Local activity history repository surviving restarts with safe fallback.
class ActivityLogRepository {
  static const key = "activity_history_v1";
  static const int maxEntries = 100;
  final StorageService _storage;

  ActivityLogRepository(this._storage);

  Future<List<ActivityEntry>> list() async {
    final rows = await _storage.readJsonList(key);
    final items = <ActivityEntry>[];
    for (final row in rows) {
      try {
        items.add(ActivityEntry.fromMap(row));
      } catch (_) {
        // skip malformed row
      }
    }
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<void> log({
    required ActivityKind kind,
    required String title,
    String detail = "",
    DateTime? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now();
    final items = await list();
    items.insert(
      0,
      ActivityEntry(
        id: "act-${now.microsecondsSinceEpoch}",
        kind: kind,
        title: title,
        detail: detail,
        timestamp: now,
      ),
    );
    final trimmed = items.length > maxEntries ? items.sublist(0, maxEntries) : items;
    await _storage.writeJsonList(key, trimmed.map((e) => e.toMap()).toList());
  }

  Future<void> clear() async {
    await _storage.remove(key);
  }
}
