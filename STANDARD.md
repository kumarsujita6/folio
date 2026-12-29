# Folio Standard 3.0.0 recovery checklist

The Standard candidate was merged into main for signed Actions builds. No public release or tag authorised. Never build Android or run Gradle locally. Keep the existing application ID com.folio.finance and only use synthetic fixtures.

- [x] Baseline 6444754. Schema 9. No unrelated changes. Flutter pub get passed. Both APKs in [v2 verification](https://github.com/kumarsujita6/folio/actions/runs/52480824150) share the same release certificate. Actual version codes 1017 and 2017 require a universal code above 2017.
- [ ] Privacy and lock. lib/app.dart, lib/core, android and test/security_guards_test.dart. No direct mail, fail closed, protect exports and updates.
- [ ] Ledger migration, reconciliation, backup integrity. lib/data, lib/features/statements, test/standard_test.dart. Compare counts and totals.
- [ ] Discovery, backfill, live work, review and consent. lib/features/sms, android. Verify replays and revocation.
- [ ] Settlement, reminders and loan schedules. Check month boundaries and linked undo.
- [ ] Forecast, activity, recurring, planning, Wallet, charts, offline questions and profiles. Check scope, provenance and missing data.
- [ ] Accessibility, demo, privacy centre, widgets and performance. Capture synthetic UI and benchmark evidence.
- [ ] Documentation, distribution and dependency review.
- [ ] Format, generate, analyze, test, native verification and Actions artifacts. Record results, open gates and upgrade instructions here before handoff.

## Implementation log

- Added schema 10 paise converters and guarded REAL migration, active payment reference fingerprints, debit ownership and statement ledger links. Snapshot validation runs before replacement. 128 tests passed in the first ledger run. Test 01 subsequently reproduced the old +2000 vs -3000 error.
- Removed network IMAP, tightened manual update URLs and native package verification. Added a protected broadcast receiver, JobScheduler catch-up engine, bounded inbox pages, structured evidence and transactional cursors. Device behaviour still needs verification.
- Added dated forecasts, scan controls and local tools. Native tests and release signing run only in Actions. No public publication.

## Candidate scope and open work

- [x] Vault lifecycle fixes in lib/app.dart. Cached platform and notification handles for disposal. Deferred shared PDF delivery rechecks the lock and visibility. test/standard_vault_test.dart exercises failed authentication, retry, pending navigation, privacy, immediate relock, HTTP client denial during tab navigation and bounded local update history.
- [x] test/standard_test.dart covers a 14-day Dec/Jan shortfall, per-account funding gaps, distinct reference replay, both settlement orders, payment undo, stale balance edits, category restore and partial live scan overlap. Current EMI matching requires a lender receipt and one independent linked EMI debit. Enabling this automation requires separate consent. Restore now rejects missing paid amounts, conflicting ledger links and duplicate keys.
- [x] Documentation, issue templates, synthetic screenshots and [nine-frame Flutter walkthrough](docs/walkthrough.gif). See [upgrade instructions](RELEASE.md) and [licensing review](SECURITY.md). The intended packages are Folio-v3.0.0.apk, Folio-v3.0.0-arm64-v8a.apk and Folio-v3.0.0-armeabi-v7a.apk with separate .sha256 files. Version 3.0.0+2019.
- [ ] Full acceptance remains open. Finish removing double rupee interfaces, transaction corrections across all sources, discovery merge and split including SIM conflicts, incomplete loan terms, scheduled and failed mandates, historical partial EMI allocation and reversals.
- [ ] Complete recurring anomaly review, rewards and waiver rules, budget rollover, advanced profile and chart filtering, profile backup controls, richer private widgets and end-to-end deletion and recovery coverage. Review data retention and confirm third-party distribution rights before publication.
- [ ] Verify the exact signed build and hashes, v2 upgrade on ARM, background delivery and permission changes, reboot reminder timing, packet capture, NFC, simulated payment handlers, accessibility and device frame measurements. No physical-device approval or public release is implied.

## Local verification before dispatch

23 targeted tests passed in standard_vault_test.dart and standard_test.dart. Flutter analysis reported no issues and the full compact run passed 172 tests. The requested handoff stops at workflow dispatch. Signing and artifact availability for this revision remain unverified.

## Candidate checkpoint

- Java 17 could not run the dependency's Robolectric suite. [JDK 21 verification](https://github.com/kumarsujita6/folio/actions/runs/52529556870) passed the application and plugin native tests at 73bd2fd. That verification intentionally skipped signing.
- Added Activity, offline Ask, monthly plans, local profile vaults, CSV mapping, privacy curtain and separated bank baseline projection. Exact reference links now survive reversed arrival order. Test 10 handles interruption and replay of 3,151 synthetic envelopes. Schema 9 fixture checks 90000.005 rounds to 9000001 paise and 289600 existing paise survive unchanged.
- Windows x64, Dart 3.14.3, Flutter test host and in-memory SQLite. Run flutter test tool/standard_benchmark_test.dart. One synthetic 50,000-row SQL insert took 105 ms. Full history plus Portfolio took 579 ms, indexed six-month read plus the same calculations took 50 ms for 3,677 rows with equal category totals. Five pages of 80 activity entries took 866 ms. Process RSS started at 244371456 bytes and peaked at 295108608 bytes. A prior run before removing repeated calendar conversions took 18746 ms for the full read and 1395 ms for six months. These are single process timings, not on-device frame measurements.
