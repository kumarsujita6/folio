# AGENTS.md

Concise engineering and CI rules for **Folio** (`com.folio.finance`).

## Build & CI Rules (Strict)

- **Never run Android APK or Gradle builds inside the Remote Agent sandbox.**
  - Forbidden commands in sandbox: `flutter build apk`, `flutter build appbundle`, `./gradlew`.
- Validate every change strictly with:
  1. `dart run build_runner build --delete-conflicting-outputs` (whenever Drift tables or codegen files change)
  2. `flutter analyze` (must pass with zero errors/warnings)
  3. `flutter test` (all unit, widget, migration, encoding, and security tests must pass)
- **Release Handoff Workflow**:
  1. Bump `version:` in `pubspec.yaml` (`X.Y.Z+<nextVersionCode>`, strictly increasing).
  2. Commit cleanly to `main` and push `origin main`.
  3. Create annotated tag `vX.Y.Z` (`git tag -a vX.Y.Z -m "..."`) and push `git push origin vX.Y.Z`.
  4. **Stop immediately after pushing the tag** — do NOT poll GitHub Actions logs (`gh run watch` / `gh run list` loops). `.github/workflows/build.yml` owns split `arm64-v8a` / `armeabi-v7a` APK builds, manifest privacy checks, `aapt2` / `zipalign` / `apksigner` gates, SHA-256 checksums, and GitHub Release publishing.

## Core Architecture & Privacy Constraints

- **Offline-first & zero telemetry**: Zero cloud AI clients, zero analytics, zero background tracking, zero ads.
- **Single network gate**: Only `lib/core/network/network_policy_guard.dart` may open HTTP/TLS sockets (manual GitHub Releases updater + opt-in IMAP TLS port 993).
- **Sensitive data minimization**: Store last 4 digits only for cards/accounts (`FolioValidators.last4`). Never persist raw SMS bodies, raw PDFs, full PANs, CVVs, PINs, or expiry dates.
- **Manifest hygiene**: Never add `READ_MEDIA_IMAGES` or `QUERY_ALL_PACKAGES`; keep `android:allowBackup="false"`.
- **Keep `test/security_guards_test.dart` green** at all times.

## Code & UI Conventions

- **Encoding**: UTF-8 without BOM. Always use explicit Dart Unicode escapes (`\u20B9`, `\u00B7`, `\u2014`, `\u2022`, `\u2026`) — keep `test/encoding_guard_test.dart` green.
- **Design system**: Use tokens from `lib/core/theme/folio_tokens.dart` (`FolioSpacing`, `FolioRadius`, `FolioBorders`, `FolioTypography`), local `Inter` font, `lucide_icons_flutter`, `FolioToast`, and `.tabular` on numeric figures.
- **UI package**: Preserve existing `package:material_ui/material_ui.dart` imports where used.
- **Synthetic tests only**: Never commit real account numbers, card digits, phone numbers, UPI IDs, or personal SMS text in tests or fixtures.
