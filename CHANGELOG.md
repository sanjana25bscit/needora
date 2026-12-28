# Changelog

---

## [5ec29d4] - 2026-12-22 09:09:07 IST

- **Progression**: `5c4fad6` -> `5ec29d4`
- **Old Commit Hash**: `5c4fad6`
- **New Commit Hash**: `5ec29d4`
- **Timestamp (IST)**: 2026-12-22 09:09:07 IST
- **Commit Message**: `fix(needora): stabilize app and trigger artifact-only APK build`

### Progression Summary
Stabilized the Needora Flutter app so static analysis is clean and widget tests pass.
Fixed failing widget flows and a progress-screen reload issue without changing unrelated behavior.
Added Android/Web Flutter scaffold files needed for APK/AAB builds.
Updated the GitHub Actions workflow to build downloadable artifacts safely.
