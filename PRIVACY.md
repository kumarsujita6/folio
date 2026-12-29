# Folio privacy and controls

There is no Folio account, backend, cloud sync, analytics or remote AI. The encrypted SQLCipher file stays on the device. A Keystore-protected secret opens the vault. Enable device authentication in Settings and leave screenshots disabled. The eye control hides the current view, including accessibility content. Anyone who can use an unlocked session can reveal it again.

## Inputs

- **READ_SMS** is optional. Folio must read inbox message text to identify supported alerts. It parses bounded batches locally and stores structured fields such as time, amount, issuer, masked tail, sanitised labels, reference fingerprints, checkpoint and review state. Sender names and message text are untrusted. Never assume an alert proves ownership or settlement.
- **RECEIVE_SMS** is separate. A protected receiver schedules an on-device inbox check through JobScheduler. The work request contains retry state only. Delivery can be delayed or restricted by Android, the installer, power controls or a force stop. Use manual catch-up. Live tracking, scan on open, posting and reminders are separate choices.
- **NFC** supports optional local card enrolment. The wallet stores a four-digit tail. Do not type full numbers, PINs, CVVs, OTPs or credentials into notes, labels or categories.
- **Documents** are selected in Android or shared to Folio. The PDF engine processes file contents in memory. Selected statement fields, transaction labels and optional saved PDF passwords reside in the vault. No IMAP connection runs. Settings can erase legacy mail credentials.
- **Notifications** are optional. Reminder text omits amounts and instrument details. Boot handling supports pending Android alarms. The launcher widget is a private shortcut with no cached financial amounts.
- Personal, family and business have separate database files on this device. They share device protection. The inbox and reminders are reserved for Personal. The demo uses an in-memory database.

## What can leave the device

Manual update checks use the public GitHub Releases endpoint. Explicit downloads use GitHub release files and approved redirect hosts. The server receives usual connection information including IP, time, generic client headers and the requested asset name. No financial fields belong in these requests.

UPI handoff, clipboard copy and exports require user action. Review the recipient and amount. The selected payment app, clipboard manager, document provider or cloud drive controls any data you give it. CSV is plaintext. Keep encrypted backups private and remember that deleting a vault cannot delete other copies.

## Pause and deletion

Disable SMS collection to stop scans and cancel scheduled work. You can also revoke permissions in Android Settings. Ignore a suggestion to retain a suppression fingerprint. Imported payments can be reverted individually. Undo changes Folio records only. Independently imported debits stay in place. Erasing the Personal vault clears records and suppression state. Enabling a new historical scan can therefore rediscover older alerts. Separate profile data and copies exported elsewhere are outside that operation. Discover offers a separate confirmed removal of imported SMS activity. It keeps suppression fingerprints, manual entries, bill data and statement lines. SMS-derived balances may need reconciliation. Category corrections are local. No cloud learning occurs.
