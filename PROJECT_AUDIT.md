# Phase 1 – Project Audit Report (Needora)

**Audit Date:** 2026-12-24  
**Workspace / Repository Root:** `c:\Users\sanjana\Desktop\test-appp`  
**Scope:** Read-only inspection; no existing files were deleted or overwritten.

---

## 1. Existing Flutter Project

- **Name:** `needora` (`Source-Code/pubspec.yaml`)
- **Version:** `1.0.0+1`
- **Description:** Offline-first relief request prioritization board, readiness guides, and triage companion.
- **Android Namespace / Application ID:** `com.example.needora` (`Source-Code/android/app/build.gradle.kts`)
- **Platforms Configured:** `android`, `web` (`Source-Code/.metadata`)
- **Dependencies:**
  - `flutter` (SDK)
  - `cupertino_icons: ^1.0.8`
  - `material_ui: ^1.13.0`
  - `shared_preferences: ^2.2.3`
- **Dev Dependencies:**
  - `flutter_test` (SDK)
  - `flutter_lints: ^4.0.0`
- **Project Layout:** `Source-Code/` already holds a complete, committed Needora Flutter application (4 tabs, persistence, Material 3 light/dark theming, Android & Web scaffolds, and 12 test files).

---

## 2. Directory Inventory

| Directory | Status | Contents Summary |
| :--- | :--- | :--- |
| `Source-Code/` | Present | `lib/` (32 Dart files), `test/` (12 Dart files), `android/`, `web/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata`, `README.md`. Ignored local artifacts present: `.dart_tool/`, `build/`, `.flutter-plugins-dependencies`, `android/local.properties`. |
| `apk/` | Present | Contains only `apk/README.md`. No local `.apk` or `.aab` binaries committed. CI workflow stages `apk/needora-1.0.0.apk` and `apk/needora-1.0.0.aab` as artifacts only. |
| `assets/` | Present | `assets/README.md`, `assets/screenshots/.gitkeep`, and untracked `assets/screenshots/01-needora-board.png` (`75,688` bytes, `21-12-2026 22:13:48`). |
| `.github/` | Present | `.github/workflows/build.yml` (`Build Needora Android & Web (artifacts only)`). |
| `setup/` | Missing at root | Not present at `c:\Users\sanjana\Desktop\test-appp`. Only present inside untracked nested repos `Common-Template/` and `test-application/`. |
| `Common-Template/` | Untracked nested repo | Separate `.git/` repo pointing to `SOCS-Elite-WR-2027/Common-Template.git` (`main` at `0bc95d4`), with untracked `Source-Code/` files (`analysis_options.yaml`, `lib/`, `pubspec.lock`, `pubspec.yaml`, `test/`). |
| `test-application/` | Untracked nested repo | Separate `.git/` repo pointing to `SOCS-Elite-WR-2027/Common-Template.git` (`main` at `0bc95d4`), clean working tree. |

---

## 3. GitHub Remote & Branch

- **Current Branch:** `main` (tracking `origin/main`)
- **Remote `origin`:**
  - Fetch: `https://github.com/SOCS-Elite-WR-2027/25BIT083.git`
  - Push: `https://github.com/SOCS-Elite-WR-2027/25BIT083.git`
- **Staged Files:** None
- **Unstaged Tracked Changes:** None
- **Untracked Entries:**
  - `Common-Template/` *(nested git repo)*
  - `assets/screenshots/01-needora-board.png`
  - `test-application/` *(nested git repo)*
- **Recent Commits:**
  - `805bfaf` `docs(changelog): record progression for 5ec29d4`
  - `5ec29d4` `fix(needora): stabilize app and trigger artifact-only APK build`
  - `5c4fad6` `feat(needora): complete Flutter app and add Android/Web CI release workflow`
  - `21a8456` `Initial commit`

---

## 4. Existing Implementation (`Source-Code/lib/` & `Source-Code/test/`)

### Source Files (`32` Dart files)

- **Entry & Scope:** `main.dart` (27), `app.dart` (50), `app_scope.dart` (29)
- **Core:** `core/utils/date_utils.dart` (8), `core/widgets/empty_state.dart` (26)
- **Data & Persistence:** `data/storage_service.dart` (59), `data/seed_data.dart` (274), `data/repositories/readiness_guide_repository.dart` (68), `data/repositories/relief_request_repository.dart` (39), `data/repositories/seed_repository.dart` (47), `data/repositories/triage_session_repository.dart` (36)
- **Models:** `models/prioritization_engine.dart` (95), `models/priority_tier.dart` (21), `models/readiness_guide.dart` (29), `models/relief_request.dart` (82), `models/triage.dart` (53)
- **Features (4-tab Material 3 `NavigationBar`):**
  - `features/shell/app_shell.dart` (80)
  - `features/board/board_screen.dart` (283), `add_request_screen.dart` (216), `request_detail_sheet.dart` (220), `widgets/request_card.dart` (88)
  - `features/guides/guides_screen.dart` (178)
  - `features/activity/activity_screen.dart` (481)
  - `features/progress/progress_screen.dart` (239)
- **Theme:** `theme/app_theme.dart` (103), `theme.dart` (5), `theme_controller.dart` (33), `tokens.dart` (17), `urgency_tokens.dart` (84), `widgets/urgency_badge.dart` (41), `widgets/urgency_card.dart` (38), `widgets/urgency_chip.dart` (27)

### Test Files (`12` Dart files)

- `activity_widget_test.dart` (54)
- `board_repository_test.dart` (50)
- `board_widget_test.dart` (49)
- `guides_widget_test.dart` (52)
- `intake_widget_test.dart` (47)
- `prioritization_engine_test.dart` (116)
- `progress_widget_test.dart` (43)
- `repository_roundtrip_test.dart` (107)
- `request_resolution_widget_test.dart` (58)
- `seed_repository_test.dart` (41)
- `storage_service_test.dart` (48)
- `widget_test.dart` (52)

No `TODO`, `FIXME`, `HACK`, or `XXX` comments exist in `Source-Code/lib/` or `Source-Code/test/`.

---

## 5. Flutter & Dart Versions

From `C:\Users\sanjana\develop\flutter\bin\cache\flutter.version.json` and direct `dart.exe --version`:

| Component | Version / Detail |
| :--- | :--- |
| **Flutter SDK** | `3.50.3` (`stable`, revision `493b58a7f990b9f69491a0116208c713946ece77`, commit date `2026-12-10 11:52:49 -0800`) |
| **Dart SDK** | `3.14.3` (`stable`, `windows_x64`, `Tue Dec 8 00:01:08 2026 -0800`) |
| **DevTools** | `2.61.0` |
| **Project `.metadata` Revision** | `493b58a7f990b9f69491a0116208c713946ece77` (matches installed SDK) |
| **Google Chrome** | Present at `C:\Program Files\Google\Chrome\Application\chrome.exe` |
| **Git** | `2.56.1.windows.2` (`C:\Program Files\Git\cmd\git.exe`) |
| **OpenCode CLI** | `1.19.6` (global config at `C:\Users\sanjana\.config\opencode\opencode.jsonc`) |

---

## 6. Existing Errors & Environment Findings

### A. Static Analysis (Dart)
Command executed: `C:\Users\sanjana\develop\flutter\bin\cache\dart-sdk\bin\dart.exe analyze` inside `Source-Code/`:

```text
Dart SDK version: 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64"
Analyzing Source-Code...
No issues found!
```

Zero analyzer errors, warnings, or lint issues.

### B. Tooling / Environment Errors
1. **`C:\Windows\System32\where.exe` is missing** (`Test-Path 'C:\Windows\System32\where.exe'` = `False`).
   - `flutter.bat --version` fails with:
     ```text
     'WHERE' is not recognized as an internal or external command,
     operable program or batch file.
     Error: Unable to find git in your PATH.
     ```
   - `dart.bat --version` fails with:
     ```text
     'WHERE' is not recognized as an internal or external command,
     operable program or batch file.
     Error: PowerShell executable not found.
     Either pwsh.exe or PowerShell.exe must be in your PATH.
     ```
   - **Impact:** `flutter test`, `flutter build`, and `flutter run -d chrome --web-port=8080` cannot be run through `flutter.bat` until `where.exe` is restored. Test suite execution is **not verified** in this audit.
2. **Python:** Missing (only Microsoft Store alias at `...\WindowsApps\python.exe`).
3. **Android SDK / `adb`:** `adb` is not on `PATH`, and neither `%LOCALAPPDATA%\Android\Sdk` nor `C:\Android\Sdk` exists.

### C. Repository, Config & Metadata Defects
1. **`CHANGELOG.md` corruption:** Contains unexpanded placeholders (`$old`, `$new`, `$ts`) and a raw form-feed byte (`0x0C` at byte offset `199`, rendering `fix(` as a broken control character + `ix(`).
2. **Missing root agent wiring:** `setup/` (including `commit-progression-changelog-builder/SKILL.md`, `AGENTS.md`, `COMMIT_COMMAND.md`, `keylogger/Windows/logs/.gitkeep`) and `opencode.json` do not exist at the repo root.
3. **Untracked nested git repositories:** `Common-Template/` and `test-application/` both contain `.git/` directories inside the root working tree; staging them unintentionally would commit gitlinks/embedded repos.
4. **Release config placeholders:** `Source-Code/android/app/build.gradle.kts` uses `applicationId = "com.example.needora"` and `signingConfig = signingConfigs.getByName("debug")` for `release` builds (default template TODOs).
5. **Web manifest placeholder metadata:** `Source-Code/web/manifest.json` still says `"description": "A new Flutter project."` and uses default Flutter blue `#0175C2`.
6. **CI test gate disabled:** `.github/workflows/build.yml` has `continue-on-error: true` on the `Run Flutter tests` step, so test failures will not block artifact builds.
