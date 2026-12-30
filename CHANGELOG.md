# Changes

## 3.0.4+2024

- Fixed Axis and similar PDF payment summaries, including wrapped columns, credit balances and statement periods. Excluded worked examples from summary fields.
- Kept current bills out of archive-only mode and added review alerts for standalone GST and fuel surcharges.

## 3.0.3+2023

- Improved light mode contrast, signed activity amounts, the spending legend and Planning cards.
- Kept the selected wallet account above neighboring cards.
- Reduced release size by targeting 64-bit ARM Android (arm64-v8a) only with one SMS-enabled APK.

## 3.0.2+2022

- Added warm light and AMOLED themes, rolling INR balances, recent ledger activity, and overdue Wallet badges.
- Added calculator operations, savings withdrawals, account selection feedback and payment, transfer and goal receipts.
- Replaced the Android launcher artwork and consolidated both ARM architectures into one SMS-enabled APK. The emulator retries interrupted ADB connections on relaunch.
- Build 2022 supports in-place updates from the v3.0.1 universal APK. Earlier v3.0.x split APKs have higher version codes and cannot update in place to this build.

## 3.0.1+2021

- Improved light and AMOLED contrast, navigation, card actions and cash coverage when balances are missing.
- Added tactile spend and transfer sheets, bank selection, exact amount entry and progress receipts.

## 3.0.0+2020

- Schema 10 stores money in integer paise and links statement categories, payment history and independent debits. Legacy backups retain their rupee representation at the import boundary.
- Manual updater checks require an exact checksum pair and Android signer and version verification. Direct IMAP was removed. Local PDF selection and Android sharing remain available.
- Added resumable SMS discovery, separate live consent, review, per-bank gaps, dated spending ranges, local profiles, CSV, offline questions and planning tools.
- Added a universal ARM download alongside both ABI packages. Each APK has a matching SHA-256 checksum.
- Integrated flutter_motion_kit v0.3.0 for a split-decimal INR hero, quick actions, a radial bill coverage gauge and a popped glass dock. Payments and savings now have a ruler slider, tactile keypad and celebratory confirmation receipt. Choose a payment source with the pocket carousel.

## 2.0.0+17

Previous public baseline at 6444754. Drift schema 9. The split APKs used Android codes 1017 and 2017.
