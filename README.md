<div align="center">

<img src="assets/icon/folio_icon.png" alt="Folio" width="96" />

# Folio

Offline-first Android wallet for tracking credit cards, loan EMIs, and bank balances — with zero ads and zero cloud sync.

[![Latest Release](https://img.shields.io/github/v/release/kumarsujita6/folio?style=flat-square&label=release&color=D9B878)](https://github.com/kumarsujita6/folio/releases)
[![Build Status](https://img.shields.io/github/actions/workflow/status/kumarsujita6/folio/build.yml?branch=main&style=flat-square&label=build)](https://github.com/kumarsujita6/folio/actions)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Platform: Android](https://img.shields.io/badge/platform-Android%207.0%2B-3DDC84?style=flat-square&logo=android&logoColor=white)](https://github.com/kumarsujita6/folio/releases)

</div>

## Why Folio?

Keeping track of credit card statement dates, loan EMIs, and liquid bank balances across multiple accounts shouldn't require linking SMS access or handing financial data to ad-driven fintech apps. Folio keeps everything in one fast, encrypted place on your phone — no accounts, no servers, and no network permissions.

## Features

- **Monthly Due Dashboard & Cash-Flow Check:** See total remaining dues for the month, payment progress, urgency badges, and whether your bank balances comfortably cover upcoming bills and EMIs.
- **Unlimited Cards, Loans & Banks:** Track as many credit cards, home/auto/personal loans, and bank accounts as you need, complete with EMI payoff progress, low-balance warnings, and payment history.
- **Built-in Procedural Card Themes:** Choose from 10 original card finishes generated on-device with metallic chip and tilt accents — no copyrighted bank logos or external assets.
- **Biometric Lock & Encrypted Vault:** Protect balances behind fingerprint, face, or device PIN authentication with automatic background re-lock and screenshot blocking enabled by default.
- **Smart Local Due Reminders:** Receive offline notifications 5 days before, 2 days before, and at 9:00 AM on the due date; reminders clear automatically once an item is marked paid.
- **Encrypted Offline Backups:** Export and restore your entire vault as a passphrase-protected encrypted file via Android's system file picker — no cloud drive required.

## Privacy & Security

| Guarantee | Implementation |
| --- | --- |
| Offline-only | No `INTERNET` or `READ_MEDIA_IMAGES` permissions; release manifests are verified in CI and `allowBackup="false"` disables automatic cloud backups. |
| Last-4 digits only | UI forms and database constraints accept only the last 4 digits — never full card numbers, CVVs, PINs, or expiry dates. |
| Encrypted local vault | Local SQLite database encrypted with AES-256 via SQLCipher, keyed by a random 256-bit secret stored in Android Keystore. |
| Biometric & `FLAG_SECURE` | Locks on launch and after 30 seconds in the background; blocks screenshots and hides balances in Recent Apps unless toggled off in Settings. |
| Encrypted backups | Backups are encrypted client-side with AES-256-GCM and PBKDF2-HMAC-SHA256 using your chosen passphrase and Android's Storage Access Framework. |

## Download

Grab the latest APK from [GitHub Releases](https://github.com/kumarsujita6/folio/releases). For automated builds from `main`, download the `folio-android-release-apk` artifact from the [Actions](https://github.com/kumarsujita6/folio/actions) tab.

## Building from Source

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build apk --release
```

## License

Licensed under the [MIT License](LICENSE).
