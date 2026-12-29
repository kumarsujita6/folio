# Folio Standard 3.0.0 recovery checklist

Work on candidate/standard-3.0.0. No public release or tag authorised. Never build Android or run Gradle locally. Keep the existing application ID com.folio.finance and only use synthetic fixtures.

- [x] Baseline 6444754. Schema 9. No unrelated changes. Flutter pub get passed. Both APKs in [v2 verification](https://github.com/kumarsujita6/folio/actions/runs/52480824150) share the same release certificate. Actual version codes 1017 and 2017 require universal code 2018.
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
- Working on dated forecasts, scan controls and local tools. Native tests and release signing run only in Actions. No public publication.

## Candidate checkpoint

- Java 17 could not run the dependency's Robolectric suite. [JDK 21 verification](https://github.com/kumarsujita6/folio/actions/runs/52529556870) passed the application and plugin native tests at 73bd2fd. That verification intentionally skipped signing.
- Added Activity, offline Ask, monthly plans, local profile vaults, CSV mapping, privacy curtain and separated bank baseline projection. Exact reference links now survive reversed arrival order. Test 10 handles interruption and replay of 3,151 synthetic envelopes. Schema 9 fixture checks 90000.005 rounds to 9000001 paise and 289600 existing paise survive unchanged.
- Windows x64, Dart 3.14.3, Flutter test host and in-memory SQLite. Run flutter test tool/standard_benchmark_test.dart. One synthetic 50,000-row SQL insert took 105 ms. Full history plus Portfolio took 579 ms, indexed six-month read plus the same calculations took 50 ms for 3,677 rows with equal category totals. Five pages of 80 activity entries took 866 ms. Process RSS started at 244371456 bytes and peaked at 295108608 bytes. A prior run before removing repeated calendar conversions took 18746 ms for the full read and 1395 ms for six months. These are single process timings, not on-device frame measurements.
