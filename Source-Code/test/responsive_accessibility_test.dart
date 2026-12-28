import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/app.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/relief_request_repository.dart";
import "package:needora/data/repositories/readiness_guide_repository.dart";
import "package:needora/data/repositories/triage_session_repository.dart";
import "package:needora/data/repositories/seed_repository.dart";
import "package:needora/models/relief_request.dart";
import "package:needora/models/triage.dart";
import "package:needora/theme/theme_controller.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("narrow 320px viewport with 1.4x text scale renders without overflow", (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    final theme = ThemeController(storage);
    await theme.load();
    final requests = ReliefRequestRepository(storage);
    final guides = ReadinessGuideRepository(storage);
    final triage = TriageSessionRepository(storage);
    final seed = SeedRepository(storage, requests, guides, triage);
    await seed.ensureSeeded();

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: NeedoraApp(
          themeController: theme,
          storage: storage,
          requests: requests,
          guides: guides,
          triage: triage,
          seed: seed,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Welcome to Needora"), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text("Board"));
    await tester.pumpAndSettle();
    expect(find.text("Relief Prioritization Board"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test("TriageSessionRepository bounds session count and clears cleanly", () async {
    SharedPreferences.setMockInitialValues({});
    final repo = TriageSessionRepository(StorageService());
    final items = List.generate(
      110,
      (i) => ActivityResult(
        scenarioId: "scn-1",
        choiceId: "c1",
        correct: true,
        score: 10,
        at: DateTime(2026, 1, 1).add(Duration(minutes: i)),
        note: "Note $i",
      ),
    );
    await repo.saveAll(items);
    expect((await repo.list()).length, TriageSessionRepository.maxSessions);

    await repo.clear();
    expect(await repo.list(), isEmpty);
  });

  test("ReliefRequest.validate enforces affectedPeople upper bound", () {
    final req = ReliefRequest(
      id: "r-big",
      title: "Large shelter surge",
      category: "Shelter",
      locationLabel: "Zone A",
      affectedPeople: 200000,
      severity: 4,
      urgencyScore: 0,
      missingInfoFields: const [],
      verifiedInfoFields: const ["accessStatus"],
      status: RequestStatus.newReport,
      recommendedAction: "",
      createdAt: DateTime(2026, 1, 1),
    );
    final errors = req.validate();
    expect(errors.containsKey("affectedPeople"), isTrue);
  });
}
