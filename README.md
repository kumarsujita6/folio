<p align="center">
  <img src="assets/icon/folio_icon.png" width="96" alt="Folio icon" />
</p>

<h1 align="center">Folio v2.0.0</h1>

<p align="center">
  Local-first Android wallet for credit cards, live unbilled cycle tracking, loan EMIs, and bank balances &mdash; with zero ads and zero cloud sync.
</p>

<p align="center">
  <a href="https://github.com/kumarsujita6/folio/releases/latest"><img src="https://img.shields.io/github/v/release/kumarsujita6/folio?label=Release" alt="Latest Release" /></a>
  <a href="https://github.com/kumarsujita6/folio/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/kumarsujita6/folio/build.yml?branch=main&label=Build" alt="Build Status" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84.svg" alt="Platform: Android" />
</p>

---

## Four views of your money

**Overview** compares unpaid card bills and this month's EMIs with liquid cash. Without a saved bank balance, it asks for an account. A recorded zero is a real balance. The next 14 days include outstanding overdue payments and a review inbox appears when alerts need confirmation.

**Wallet** opens a swipeable card deck. Pull down at the top or tap All Cards. Select a card to review its statement dates, source, payments, unbilled transactions and statement archive. Use Start new cycle when entering a replacement bill manually, including any carry-forward.

**Money** groups bank accounts and loans. Record income or expenses, transfer between accounts, reconcile a balance and search the ledger. Marking a monthly EMI paid can deduct from a linked account. Choose Record only if the debit already appears there.

**Insights** has a 30-day runway, six months of gross spending by category, monthly spending versus billed totals, utilization and flagged charges. Tap or slide across a chart for exact values. The forecast subtracts known bills and scheduled EMIs without assuming income or future purchases. Available credit is estimated when an issuer limit snapshot is missing.

Open Settings from the Overview or Insights gear. **Load Demo Data** opens a separate in-memory vault with synthetic purchases, bills and accounts. Closing it discards changes. External payments and reminders are disabled there.

## Paying a bill

Select Full Due, Min Due or Custom. For a verified issuer UPI ID, use Open UPI App and check the recipient. Quick Pay via App copies the amount and opens a payment app for manual bill payment. App availability and issuer acceptance vary.

Returning to Folio opens Log Payment. Confirm success in the payment app before recording. Choose a bank only if its balance still needs the debit. Payment and debit are committed together. Reverting a linked payment posts a compensating credit.

## Local architecture

- Flutter and Riverpod render a Drift ledger. Schema 9 keeps dated bill cycles and bank-linked payment rows. Totals use integer paise. Old vaults preserve original rows and flag ambiguous imported payment balances for review.
- Due dates stay anchored across month boundaries. Only active payments in that cycle reduce the bill. Unbilled spending begins after the statement date. A PDF review shows opening balance, purchases, EMIs, charges, credits and unexplained differences. Enter a missing statement total explicitly.
- Scans use structured review items and deterministic identifiers. Card payments require exact card context and confirmation. Historical PDFs default to archive. Mailbox identifiers are scoped by host, port, account, folder and UIDVALIDITY.
- Figures are INR only. Use the posted INR value for foreign transactions. Folio does not fetch exchange rates. Check parsed totals and dates against the original statement before accepting them.
- Both themes use local Inter fonts, Lucide icons and reduced-motion support. Optional NFC enrollment retains only the card tail and network.

## Privacy & Security

| Guarantee | Implementation |
| --- | --- |
| Local-First Vault | Encrypted Drift + SQLCipher AES-256 database with a random 256-bit key in Android Keystore. Zero cloud AI, zero telemetry, zero ads, and zero background calls. |
| Strictly Gated Network | `INTERNET` permission is gated behind a single `NetworkPolicyGuard`: user-triggered GitHub Releases update checks (`api.github.com/repos/kumarsujita6/folio/releases/latest` + GitHub asset CDNs with per-file SHA-256 verification) and optional opt-in IMAP Sync (user host, TLS port `993`). |
| Last 4 Digits Only | Never asks for, stores, or logs full 16-digit card numbers, CVVs, PINs, or expiry dates (NFC wipes APDU bytes in RAM immediately). |
| Zero Raw PDF / SMS Retention | Statement PDFs, IMAP attachments, and SMS alert bodies are processed in memory and discarded immediately. Diagnostic text inspection is RAM-only. |
| Screen & Backup Protection | Biometric gate with 30-second auto-lock, `FLAG_SECURE` enabled by default, `android:allowBackup="false"`, and no `READ_MEDIA_IMAGES` or `QUERY_ALL_PACKAGES` permissions. |
| Encrypted Offline Backups | Passphrase-encrypted AES-256-GCM JSON export/restore via Android Storage Access Framework (backward-compatible with older backups). |

## Download

Download the latest signed split APK from **[GitHub Releases](https://github.com/kumarsujita6/folio/releases/latest)**:
- **`arm64-v8a`** &mdash; Recommended for most modern 64-bit Android phones.
- **`armeabi-v7a`** &mdash; For older 32-bit Android phones.

Already using Folio? Tap **Settings &rarr; Check for Updates** and Folio will automatically select, verify, and install the right package for your device.

## Development and release

Run `flutter pub get`, then `dart run build_runner build --delete-conflicting-outputs` after Drift changes. Validate with `flutter analyze` and `flutter test`. Tests use synthetic data.

The [release workflow](.github/workflows/build.yml) caches Gradle dependencies, builds both split APKs, checks the merged manifest, and verifies package metadata, alignment and signatures with `aapt2`, `zipalign` and `apksigner`. Each APK has a matching `.sha256` file.

## License & Credits

Released under the [MIT License](LICENSE).

- Typography: **Inter** (bundled locally offline under [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt), SIL Open Font License 1.1).
- Iconography: **Lucide Icons** (ISC License) via `lucide_icons_flutter` (MIT License), tree-shaken at release build time.
