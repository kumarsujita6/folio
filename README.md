<p align="center">
  <img src="assets/icon/folio_icon.png" width="96" alt="Folio icon" />
</p>

<h1 align="center">Folio</h1>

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

## Why Folio?

Managing multiple credit cards, live unbilled spends, loan EMIs, and bank balances across spreadsheets or ad-heavy fintech apps means either losing track before month-end or handing your financial data to third-party servers. Folio keeps your entire cycle ledger inside an encrypted vault directly on your phone.

## Features

- **Obsidian & Liquid Titanium UI (v1.0.0)** &mdash; Pure `#000000` AMOLED dark mode and Porcelain & Ink light mode featuring a floating frosted-glass capsule dock, custom bubbly spring switches, ambient card-synced glow, and smooth spring physics across every interaction (respecting reduced-motion accessibility settings).
- **Focused Home Command Center** &mdash; Frameless editorial balance header, spring-sliding segmented pill (`Due` | `Unbilled` | `All`), horizontal swipe card switching with expanding dot indicators, pull-down Samsung Wallet-style cascade stack, and a unified action module that fits effortlessly above the fold.
- **Architectural Banks & Loans Ledger** &mdash; Sleek obsidian/porcelain bank account cards with bank-accent edge glow bars and loan EMI cards with glowing payoff progress bars and linked auto-debit balance checks.
- **Smart Statement PDF Engine (`C`-Rupee Glyph Fix)** &mdash; Share password-protected Indian credit card PDFs straight from Gmail or pick them via SAF. Reconstructs coordinate-sorted rows in a background isolate, normalizes legacy `C`-encoded Rupee glyphs (e.g., modern HDFC statements), reconciles debits against `PURCHASES/DEBIT`, flags hidden GST / EMI interest charges, tags `Insurance` and `EMI Installment` rows, and merges matching unbilled transactions without duplicates.
- **Procedural Card Themes & Vector Emblems** &mdash; 10 built-in procedural card themes with issuer auto-matching and geometric emblems for `Visa`, `Mastercard`, `RuPay`, `Diners Club`, `Amex`, and `Other` &mdash; zero copyrighted bank logos.
- **Offline NFC Tap-to-Add** &mdash; Optional contactless `IsoDep` read extracts only the last 4 digits, network, and an issuer skin suggestion while wiping raw APDU bytes in memory immediately (support varies by issuer).
- **UPI Quick-Pay** &mdash; Uses Android `upi://pay` intents directly with installed UPI apps (no `QUERY_ALL_PACKAGES`), supports verified bill-pay VPAs and last-4 templates (Axis/ICICI), plus a Copy `₹` BBPS fallback and advisory confirmation on return.
- **Optional On-Device SMS & Direct IMAP Sync** &mdash; Opt-in local parsers for Indian bank bill, spend, EMI, payment, and balance alerts with review-before-apply. IMAP connects directly over TLS port 993 to your mail server (e.g., `imap.gmail.com` with a 16-character Google App Password) with PDF attachments read in RAM only.
- **Native In-App Updater (ABI-Aware, Manual Only)** &mdash; Tap **Settings &rarr; Check for Updates** to check GitHub Releases for newer builds. Folio automatically detects your phone's CPU architecture (`arm64-v8a` or `armeabi-v7a`), downloads only the matching APK into private cache with progress & cancellation, verifies its exact paired `.sha256` digest, and hands off directly to Android's package installer.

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

## Building from Source

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
```

## License & Credits

Released under the [MIT License](LICENSE).

- Typography: **Inter** (bundled locally offline under [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt), SIL Open Font License 1.1).
- Iconography: **Lucide Icons** (ISC License) via `lucide_icons_flutter` (MIT License), tree-shaken at release build time.
