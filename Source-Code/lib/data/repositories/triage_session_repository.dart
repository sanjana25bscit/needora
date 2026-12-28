import "../storage_service.dart";
import "../../models/triage.dart";

class TriageSessionRepository {
  static const key = "triage_sessions_v1";
  static const int maxSessions = 100;
  final StorageService _storage;
  TriageSessionRepository(this._storage);

  Future<List<ActivityResult>> list() async {
    final rows = await _storage.readJsonList(key);
    final items = <ActivityResult>[];
    for (final row in rows) {
      try {
        items.add(ActivityResult.fromMap(row));
      } catch (_) {
        // skip malformed row
      }
    }
    items.sort((a, b) => b.at.compareTo(a.at));
    return items;
  }

  Future<void> saveAll(List<ActivityResult> items) async {
    final bounded = items.length > maxSessions ? items.sublist(0, maxSessions) : items;
    await _storage.writeJsonList(key, bounded.map((e) => e.toMap()).toList());
  }

  Future<void> add(ActivityResult result) async {
    final items = await list();
    items.insert(0, result);
    await saveAll(items);
  }

  Future<void> clear() async {
    await _storage.remove(key);
  }

  Future<int> totalScore() async {
    final items = await list();
    var sum = 0;
    for (final r in items) {
      sum += r.score;
    }
    return sum;
  }
}
