import "../storage_service.dart";
import "../seed_data.dart";
import "../../models/readiness_guide.dart";

class ReadinessGuideRepository {
  static const key = "readiness_checklist_v1";
  final StorageService _storage;
  ReadinessGuideRepository(this._storage);

  /// Single canonical source of guide definitions.
  List<ReadinessGuide> seeded() => SeedData.readinessGuides();

  Future<Map<String, List<String>>> loadCompletions() async {
    final map = await _storage.readJsonMap(key);
    final out = <String, List<String>>{};
    for (final entry in map.entries) {
      final v = entry.value;
      if (v is List) {
        out[entry.key] = v.whereType<String>().toList();
      }
    }
    return out;
  }

  Future<void> saveCompletions(Map<String, List<String>> completions) async {
    await _storage.writeJsonMap(key, completions);
  }

  Future<void> setItemDone(String guideId, String itemId, bool done) async {
    final all = await loadCompletions();
    final current = all[guideId]?.toSet() ?? <String>{};
    if (done) {
      current.add(itemId);
    } else {
      current.remove(itemId);
    }
    all[guideId] = current.toList();
    await saveCompletions(all);
  }

  Future<void> resetGuide(String guideId) async {
    final all = await loadCompletions();
    all[guideId] = <String>[];
    await saveCompletions(all);
  }

  Future<void> resetAll() async {
    final empty = <String, List<String>>{
      for (final g in SeedData.readinessGuides()) g.id: <String>[],
    };
    await saveCompletions(empty);
  }
}
