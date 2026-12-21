<div align="center">

<img src="assets/icon/folio_icon.png" alt="Folio" width="96" />

# Folio

Local-first Android wallet for tracking credit cards, loan EMIs, and bank balances — with zero ads, zero telemetry, and opt-in AI insights.

[![Latest Release](https://img.shields.io/github/v/release/kumarsujita6/folio?style=flat-square&label=release&color=D9B878)](https://github.com/kumarsujita6/folio/releases)
[![Build Status](https://img.shields.io/github/actions/workflow/status/kumarsujita6/folio/build.yml?branch=main&style=flat-square&label=build)](https://github.com/kumarsujita6/folio/actions)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Platform: Android](https://img.shields.io/badge/platform-Android%207.0%2B-3DDC84?style=flat-square&logo=android&logoColor=white)](https://github.com/kumarsujita6/folio/releases)

</div>

## Why Folio?

Keeping track of credit card statement dates, loan EMIs, and liquid bank balances across multiple accounts shouldn't require handing financial data to ad-driven fintech apps. Folio keeps everything in an encrypted SQLCipher vault on your phone — with optional on-device SMS parsing, statement PDF analysis, offline UPI Quick-Pay, and opt-in bring-your-own-key Gemini AI brainstorming.

## Features

- **Monthly Due Dashboard & Cash-Flow Check:** Track total remaining dues, payment progress, urgency badges, and whether your bank balances cover upcoming bills and EMIs.
- **Unlimited Cards, Loans & Banks:** Supports Visa, Mastercard, RuPay, Diners Club, Amex, and Other cards with 10 procedural card themes and minimalist vector network emblems.
- **NFC Tap-to-Add (Optional):** Tap a contactless card to auto-fill only its last 4 digits and network. Full card numbers and expiry dates are zeroed in memory immediately. Contactless support varies by issuer (especially RuPay, Amex, and Diners Club).
- **Offline UPI Quick-Pay:** Launch installed UPI apps via Android's `upi://pay` intent (no `QUERY_ALL_PACKAGES`) with exact remaining due pre-filled for verified VPAs, or one-tap Copy ₹ + BBPS fallback. Always confirm the card issuer recipient name in your UPI app before entering your PIN.
- **Smart Statement Engine:** Share password-protected bank statement PDFs directly from Gmail or import via Storage Access Framework. Decrypted on-device in a background isolate to extract dues, categories, fees, and duplicate charges without storing raw PDFs.
- **Optional On-Device SMS Sync:** Opt-in inbox parsing for Indian bank bill, EMI, payment, and balance alerts with a review-before-apply sheet. Raw SMS text is never stored or sent anywhere.
- **Opt-In BYOK Gemini AI Brainstormer:** Disabled by default. Bring your own Gemini API key (stored in Android Keystore) to analyze strictly anonymized summaries (`Card A`, `Loan 1`, category totals) with a full JSON preview before sending.

## Privacy & Security

| Guarantee | Implementation |
| --- | --- |
| Local-first vault | Local-first encrypted storage; `INTERNET` permission is used strictly for opt-in BYOK Gemini AI requests (zero telemetry, zero ads, zero background calls, anonymized payloads only) enforced via a single allowlisted gateway (`generativelanguage.googleapis.com`). |
| Last-4 digits only | UI forms, NFC reader, and database constraints accept only the last 4 digits — never full card numbers, CVVs, PINs, or expiry dates. |
| Encrypted local vault | SQLite database encrypted with AES-256 via SQLCipher, keyed by a random 256-bit secret stored in Android Keystore. |
| Biometric & `FLAG_SECURE` | Locks on launch and after 30 seconds in the background; blocks screenshots and hides balances in Recent Apps unless toggled off in Settings. |
| Minimal permissions | `READ_MEDIA_IMAGES` and `QUERY_ALL_PACKAGES` are strictly absent and blocked in CI; `allowBackup="false"` disables automatic cloud backups. |
| Encrypted backups | Export and restore JSON backups encrypted client-side with AES-256-GCM and PBKDF2-HMAC-SHA256 using Android's Storage Access Framework. |

## Download

Grab the latest signed APK from [GitHub Releases](https://github.com/kumarsujita6/folio/releases). Automated builds from `main` are uploaded to the [Actions](https://github.com/kumarsujita6/folio/actions) tab.

## Building from Source

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build apk --release
```

## License

Licensed under the [MIT License](LICENSE).
