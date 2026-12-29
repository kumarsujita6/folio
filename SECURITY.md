# Security and third-party terms

Report security problems privately through GitHub private vulnerability reporting if available. Otherwise request a private reporting channel without sharing a sample, exploit details, financial data, logs, keys or backups. Never post live identifiers or secrets.

## Boundaries

- The package is com.folio.finance. Protect the signing key, CI credentials and Keystore-backed vault key. Build credentials belong only in trusted release steps. Compare the installed and candidate signing certificates before any upgrade. See [Android app signing](https://developer.android.com/studio/publish/app-signing).
- GitHub checks and downloads must use NetworkPolicyGuard. Keep native Internet clients, remote fonts, telemetry SDKs, background updater calls, arbitrary redirects and direct mail protocols out of Folio. Source checks and an offline emulator smoke test have narrower coverage than packet capture.
- Keep the SMS receiver protected by BROADCAST_SMS and the job service by BIND_JOB_SERVICE. Treat inbox text as untrusted, use bounded pages and avoid storing message bodies. See [Android SMS events](https://developer.android.com/reference/android/provider/Telephony.Sms.Intents) and [persistent background work](https://developer.android.com/develop/background-work/background-tasks/persistent).
- Preserve SQLCipher, authenticated backup encryption, the in-place migration and rollback tests. Never suggest deleting a locked vault to fix authentication. Keep existing data and a known-good encrypted backup.

## Licence review

The candidate's direct dependency licence files were inspected from the resolved package cache. Drift, flutter_riverpod, sqlite3 and lucide_icons_flutter have MIT notices. Cryptography uses Apache 2.0. Flutter and the storage, local authentication, notifications, intl, material_ui, path, path_provider, sensors_plus and timezone packages include BSD-style redistribution terms. Retain notices including Inter OFL and the Lucide icon attribution. A complete transitive and native redistribution review is outstanding.

Syncfusion Flutter PDF 36.x requires its own licence. The local package notice lists a commercial option and a Community option. The [vendor eligibility and registration page](https://www.syncfusion.com/products/communitylicense) lists revenue below USD 1 million, at most five developers and ten employees, plus funding and organisation restrictions. The bundled package notice says fewer than five developers. Resolve any discrepancy with the vendor. Open-source projects must contact the vendor to register before relying on the Community License. Eligibility and registration have not been established for this repository. Verify entitlement before public distribution or replace the implementation behind lib/features/statements/services/pdf_unlock_service.dart and repeat locked-PDF and extraction tests.

## Future Play submission

This build targets GitHub. Review [Google Play SMS permissions](https://support.google.com/googleplay/android-developer/answer/10208820) and submit accurate declarations for the intended core use. Access may be denied or limited by the installer. If the required approval is unavailable, remove restricted access and retain manual workflows. The [installer permission policy](https://support.google.com/googleplay/android-developer/answer/12085295) restricts REQUEST_INSTALL_PACKAGES. Remove self-updating and the installer permission for a Play distribution unless explicitly permitted. Do not bypass Android restrictions. No Play acceptance is implied.
