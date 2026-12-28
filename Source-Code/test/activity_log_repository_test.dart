import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/activity_log_repository.dart";
import "package:needora/models/activity_entry.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("ActivityLogRepository persists entries newest-first and handles clear", () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    final repo = ActivityLogRepository(storage);

    await repo.log(
      kind: ActivityKind.requestCreated,
      title: "Created first",
      timestamp: DateTime(2026, 12, 20, 8, 0),
    );
    await repo.log(
      kind: ActivityKind.gapVerified,
      title: "Verified gap",
      timestamp: DateTime(2026, 12, 20, 9, 0),
    );

    final items = await repo.list();
    expect(items.length, 2);
    expect(items.first.title, "Verified gap");

    await repo.clear();
    expect(await repo.list(), isEmpty);
  });
}
