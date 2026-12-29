# Changes

## 3.0.0+2019 candidate

- Schema 10 stores money in integer paise and links statement categories, payment history and independent debits. Legacy backups retain their rupee representation at the import boundary.
- Manual updater checks require an exact checksum pair and Android signer and version verification. Direct IMAP was removed. Local PDF selection and Android sharing remain available.
- Added resumable SMS discovery, separate live consent, review, per-bank gaps, dated spending ranges, local profiles, CSV, offline questions and planning tools.
- Added a universal ARM download alongside both ABI packages. Candidate workflows do not publish a release.
- Read [known gaps and test evidence](STANDARD.md) before testing.

## 2.0.0+17

Previous public baseline at 6444754. Drift schema 9. The split APKs used Android codes 1017 and 2017.
