# needora

## Needora — Relief Request Prioritization & Readiness Companion

Needora (`com.needora.app`) is an offline-first Flutter application (Android + Chrome/Web) built to prevent information-gap delays during relief coordination.

### Core Features
1. **Splash & Branded Launch**: Animated navy-to-teal startup screen (`SplashScreen`).
2. **Dashboard**: Executive overview with responsive KPI tiles, priority distribution bars, quick actions, and recent offline activity feed.
3. **Board**: Prioritized relief requests grouped by urgency tier (`Critical`, `High`, `Moderate`, `Monitor`), live search with clear button, category/status/info-gap filters, sorting, resettable empty state, request detail gap verification, edit/delete actions, and validated field intake form.
4. **Guides**: Focused **Prevention**, **Readiness**, and **Appropriate Action** playbooks across disaster categories with persistent checklists.
5. **Activity**: Interactive relief triage exercise under partial/ambiguous information with instant safety & gap-detection scoring, accurate session-relative scoring, and rationale feedback.
6. **Progress**: Live dashboard summarizing triage scores, accuracy, learning achievements, request status distribution, checklist completion, and activity history.

### Architecture & Reliability
- **Offline-first persistence:** `StorageService` (`shared_preferences`) with defensive JSON validation, bounded history (`maxSessions = 100`, `maxEntries = 100`), error-state retry views across all async tabs, and automatic seed integrity checks.
- **Accessibility & Responsiveness:** Material 3 light & dark themes, semantic urgency tokens (never relying on color alone), `LinearProgressIndicator` screen-reader labels/values, and responsive layouts tested at `320px` width and `1.4x` text scale.

### Project Structure
- `Source-Code/` — Flutter application (`lib/`, `test/`, `android/`, `web/`, `pubspec.yaml`, `analysis_options.yaml`)
- `.github/workflows/flutter-build.yml` — Primary CI workflow running `flutter analyze`, `flutter test`, web release build, and Android release APK/AAB artifact builds
- `apk/` — Output folder documentation for release `.apk` / `.aab` artifacts
- `assets/` — Screenshot assets directory
- `IMPLEMENTATION_PLAN.md` — Architecture and verification plan
- `PROJECT_AUDIT.md` — Static analysis and repository audit notes

### Verification Commands
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter build apk --release
```
