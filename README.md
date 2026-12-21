# Folio

**Open-source, offline-first, ad-free, zero-tracking Flutter Android app for managing unlimited Credit Cards, Loans/EMIs, and Bank Accounts.**

## Privacy & Security Guarantees

- **100% Offline (Zero Cloud)**: `android.permission.INTERNET` and `android.permission.READ_MEDIA_IMAGES` are intentionally excluded from `AndroidManifest.xml`, and `android:allowBackup="false"` prevents automatic cloud backups. CI automatically verifies the merged release manifest stays clean.
- **Last 4 Digits Only**: Folio never requests, accepts, or stores full 16-digit card numbers, CVVs, PINs, or expiry dates anywhere in the UI or database.
- **AES-256 Encrypted Local Vault**: Powered by `drift` + SQLCipher (bundled via `sqlite3` v3 Dart build hooks with `source: sqlcipher`), keyed by a random 256-bit key generated via `Random.secure()` and protected inside Android Keystore via `flutter_secure_storage`.
- **Biometric Gate & 30s Auto-Lock**: Unlocks via fingerprint, face, or device credentials (`local_auth`), automatically re-locking after 30 seconds in the background.
- **Screen Protection (`FLAG_SECURE`)**: Blocks screenshots and hides balances in Android Recent Apps by default, with a Settings toggle to allow screenshots if desired.
- **Encrypted Local Backup & Restore**: Export/restore JSON snapshots encrypted with **AES-256-GCM + PBKDF2-HMAC-SHA256** using Android's Storage Access Framework (`ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`).

## Features (Phase 1 MVP)

- **Month-End Command Center**: `TOTAL DUE` (with unpaid count badge) and `ALL ACCOUNTS` pill switcher, rolling odometer total, paid progress bar, and Cash-Flow Check pill comparing total bank balances against remaining monthly dues.
- **Procedural Card Skin Engine (Zero Copyrighted Logos)**: 10 bespoke `CustomPainter` luxury skins (`midnight_cyber`, `royal_sapphire`, `crimson_silk`, `brushed_obsidian`, `oceanic_slate`, `terracotta_glow`, `emerald_carbon`, `matte_gold`, `arctic_silver`, `velvet_violet`) with metallic EMV chips, NFC waves, surface grain, inner edge rim, and Smart Auto-Match keyword suggestions.
- **Tactile Wallet UX**: Stacked card deck with subtle 3D gyroscope tilt and diagonal metallic sheen (`sensors_plus`), sticky `ALL (N)` mini-card thumbnail dock, color-coded urgency badges, `Copy ₹` button, morphing emerald checkmark `Mark Paid` button, crisp haptics, and `Hero` transitions into detail & payment-history screens.
- **Loans / EMIs & Bank Accounts**: Unlimited accounts with horizontal vault-card layouts, EMI payoff progress bars, next debit dates, and linked bank account balance warnings.
- **Local Due-Date Reminders**: Offline scheduled notifications at **5 days before**, **2 days before**, and **9:00 AM on the due date** (`flutter_local_notifications` + `timezone`), automatically cancelled when marked paid.
- **Dual Theme**: Pitch-Black AMOLED Dark Mode (`#000000` / `#0E0E12`) by default, plus a Crisp Minimalist Light Mode toggle in Settings.
- **Instant Testing**: Built-in **Load Sample Data** and **Clear All Data** controls in Settings.

## Project Structure

```text
lib/
  core/        # Theme tokens, currency/due-date/cash-flow utils, validators, security/backup/notification services
  data/        # Drift + SQLCipher database, Keystore key manager, sample data, repository, Riverpod providers
  features/    # cards/, loans/, banks/, settings/, lock/, shell/
test/          # Unit tests (due dates, cash-flow math, skin auto-match, encrypted backup round-trip, security guards)
```

## Development

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

### Optional Release Signing in GitHub Actions

By default, `.github/workflows/build.yml` falls back gracefully to debug signing if signing secrets are not set. To sign release APKs with your keystore, add these repository secrets:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Tagging a commit with `v*` (e.g., `v0.1.0`) automatically attaches `app-release.apk` to a GitHub Release.

## License

MIT License — see [LICENSE](LICENSE).
