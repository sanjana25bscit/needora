# needora

## Needora — Relief Request Prioritization & Readiness Companion

Needora is an offline-first Flutter application (Android + Chrome/Web) designed to prevent information-gap delays during relief coordination.

### Core Features
1. **Dashboard**: Executive overview with active counts, priority distribution, and recent activity feed.
2. **Board**: Prioritized relief requests grouped by urgency tier (`Critical`, `High`, `Moderate`, `Monitor`), live search, category filters, an **Information gaps only** filter, request detail gap-resolution sheet, and field intake form.
3. **Guides**: Focused **Prevention**, **Readiness**, and **Appropriate Action** playbooks with persistent checklists.
4. **Activity**: Interactive relief triage exercise under partial/ambiguous information with instant safety & gap-detection scoring and rationale feedback.
5. **Progress**: Live dashboard summarizing triage scores, attempt history, board resolution metrics, and readiness checklist completion.

### Project Structure
- `Source-Code/` — Flutter application (`lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`)
- `.github/workflows/` — Cloud CI workflows running `flutter analyze`, `flutter test`, web build, and Android release APK/AAB builds
- `apk/` — Output folder documentation for release `.apk` / `.aab` artifacts
- `assets/` — Screenshot assets directory
- `IMPLEMENTATION_PLAN.md` — Architecture and implementation summary
