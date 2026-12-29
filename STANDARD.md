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
