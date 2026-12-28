# Implementation Plan — Needora (Flutter)

## 1. Goal
- **Problem:** Information gaps (missing location, contact, access status, headcount, medical need, or hazard context) slow safe decisions on a relief request prioritization board.
- **Solution & Outcome:** Needora provides an offline-first Material 3 mobile & web interface across a branded splash screen and five focused tabs (**Dashboard**, **Board**, **Guides**, **Activity**, **Progress**) so users can review active needs, resolve missing information gaps safely, follow preparedness checklists, practice triage decisions, and review saved results.

## 2. Screen Map & Navigation
Persistent Material 3 `NavigationBar` / `NavigationRail` (`AppShell`):
1. **Dashboard** (`DashboardScreen`) — Responsive KPI tiles, priority distribution, quick actions, and recent activity feed.
2. **Board** (`BoardScreen`, `RequestDetailSheet`, `AddRequestScreen`) — Urgency-grouped relief requests, search with clear control, category/status/info-gap filters, sorting, gap verification, edit/delete actions, and validated request intake.
3. **Guides** (`GuidesScreen`) — Category-filtered Prevention, Readiness, and Appropriate Action playbooks with saved checklist completion.
4. **Activity** (`ActivityScreen`) — Interactive triage scenario challenge with scoring, safety/gap feedback, recommended triage order, retry/clear controls, and saved attempt history.
5. **Progress** (`ProgressScreen`) — Triage score metrics, request status bars, achievements, readiness completion bars, attempt detail modal, activity history, and confirmed local reset.

## 3. Data Model & Offline-First Persistence
- Storage: `shared_preferences` wrapped in `StorageService` (Android & Chrome/Web compatible, exception-safe fallback, zero backend/login).
- Models (`lib/models/`): `ReliefRequest`, `PriorityTier`, `PrioritizationEngine`, `ReadinessGuide`, `ChecklistItem`, `TriageScenario`, `TriageChoice`, `ActivityResult`, `ActivityEntry`.
- Repositories (`lib/data/repositories/`): `ReliefRequestRepository`, `ReadinessGuideRepository`, `TriageSessionRepository`, `ActivityLogRepository`, `SeedRepository`.

## 4. Theme & Structure
- Material 3 light & dark themes (`AppTheme`, `ThemeController`) with high-contrast semantic `UrgencyToken` levels (`Critical`, `High`, `Moderate`, `Ready / Verified`, `Info gap`) and screen-reader progress semantics.
- Package ID: `com.needora.app` (`Source-Code/android/app/build.gradle.kts`, `Source-Code/pubspec.yaml` -> `name: needora`).

## 5. Verification & CI Delivery
- Primary GitHub Actions workflow (`.github/workflows/flutter-build.yml`) runs `flutter analyze`, `flutter test`, `flutter build web --release`, `flutter build apk --release`, and `flutter build appbundle --release`, uploading APK, AAB, and Web build artifacts.
- Manual trigger workflow (`.github/workflows/build.yml`) supports on-demand artifact builds without duplicate push runs.
