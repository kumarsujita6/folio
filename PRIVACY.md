# Folio privacy and controls

There is no Folio account, backend, cloud sync, analytics, remote font, remote logo, or remote AI. The encrypted SQLCipher file stays on the device. A Keystore-protected secret opens the vault. Enable device authentication in Settings and leave screenshots disabled. The hide-amounts control replaces the view with an offstage privacy curtain so financial figures are absent from semantics, previews, tooltips, and frames while hidden.

## Inputs

- **READ_SMS** is optional. Folio reads inbox message text locally to identify supported financial alerts. It parses bounded, sorted pages on-device and stores structured facts only: dates, integer paise amounts, issuer/category labels, masked last-four tails, salted reference fingerprints, scan cursor metadata, and review state. Sender headers and message text are untrusted. Raw SMS bodies are never persisted to the database, logs, backups, or worker arguments.
- **RECEIVE_SMS** is separate and optional. A protected receiver schedules a local inbox catch-up check through JobScheduler. Work arguments contain retry state only. Delivery may be delayed or restricted by Android, power management, or device lock; when locked, catch-up defers until unlock. History scan, live tracking, auto-apply, automatic bill fill, card settlement, EMI settlement, and reminders are independent opt-in controls.
- **NFC** supports optional local card enrolment. The wallet stores only the four-digit tail and network. Full PANs, CVVs, PINs, OTPs, and expiry dates are never persisted.
- **Documents** are selected locally through Android SAF or shared to Folio. The PDF engine processes file bytes in memory. Selected statement fields, transaction labels, and optional user-saved PDF passwords live inside the encrypted vault. No IMAP or mail sync runs in Folio 4.0; Settings can erase any legacy mail credentials.
- **Notifications** are optional. Reminder text is generic (`Open Folio to review an upcoming payment.`) and omits amounts and instrument details. Android scheduling does not guarantee delivery.
- **Diagnostics** (`SMS Debugger`) run the same local classifier as inbox scanning strictly in RAM. Clipboard export contains only rule version, status counts, and outcome code counts — never senders, message text, snippets, amounts, dates, references, hashes, or identifiers.
- Personal, family, and business profiles use separate local vault files. SMS inbox access and reminders stay reserved for Personal. The demo uses an in-memory database.

## What can leave the device

Manual update checks use the public GitHub Releases API (`https://api.github.com/repos/kumarsujita6/folio/releases/latest`). Explicit downloads use allowlisted GitHub release hosts and verify every HTTPS redirect and paired `.sha256` checksum before verifying package identity, version, and signing certificate natively. GitHub receives standard connection metadata (IP address, time, generic client headers, requested asset name). No financial fields, alerts, personal identifiers, or diagnostic payloads are included. The session-only updater request list in Settings shows the last 20 attempted domains, actions, and times in memory without writing them to disk.

UPI handoff, clipboard copy, and exports require explicit user action. Review recipients and amounts before confirming. CSV exports are plaintext. Keep encrypted `.folio` backups private and store passphrases offline.

## Pause, data categories, and deletion

Disabling SMS collection stops scans and cancels scheduled live work. You can also revoke permissions in Android Settings at any time. Ignoring an alert retains its suppression fingerprint so rescans do not repeatedly queue it. Restoring a backup never silently reactivates SMS consent (`cursor` and `device` records are excluded from backup export and import).

Settings shows counts of stored data categories (evidence, learned rules, review queue items, suppression keys, and payment records). Discover provides a confirmed removal of imported SMS activity that keeps suppression fingerprints, manual transactions, bills, and imported statement lines intact. Erasing the Personal vault clears all local records and suppressions.
