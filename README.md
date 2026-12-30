# Folio 3.0.4

Folio is an offline Android wallet for cards, accounts, instalments and upcoming cash needs. It uses INR and stores financial records on the device.

## Installation

1. Download **Folio-v3.0.4-arm64-v8a.apk** and its matching checksum from [Folio v3.0.4 on GitHub Releases](https://github.com/kumarsujita6/folio/releases/tag/v3.0.4) for 64-bit ARM Android (`arm64-v8a`) only. Check the paired SHA-256 file and signer using the [release guide](RELEASE.md).
2. If you already use Folio, export an encrypted backup and keep the passphrase offline. If you installed a v3.0.x split APK, keep your current installation and wait for a higher version code. On compatible devices running v3.0.3, install this update without uninstalling or clearing storage.
3. Open the app and compare your balances and statements. Direct mail sync has been retired. Use the Android file picker or share a PDF from mail. Settings can remove old mail credentials without deleting imported statements.

## A first session

- Try **Demo** for an isolated, temporary example. Or set up a bank, card or loan manually. Missing cash information makes a forecast incomplete.
- **Discover** asks before accessing SMS. Scan a selected period, pause and resume, inspect grouped evidence and confirm only your own instruments. Banks can be confirmed together. Complete a new card's schedule manually. Automatic settlement is a separate opt-in for exact receipt and funding debit pairs. Default repayment review remains available. Matching a current EMI also requires a lender receipt and a unique linked bank debit with the same reference. Enable this separately or review a single receipt in Discover. The issuer formats covered by tests are listed in the [contribution guide](CONTRIBUTING.md). Recognition can fail.
- **Overview** shows how far recorded cash goes after reserves and dated obligations. Choose a period and tap **See calculation** or the balance label. Assign card funding accounts in **Plan**. An account can run short even if the combined balance is positive. Unbilled purchases and forecast income stay out of the base cash figure.
- **Activity** searches on-device entries and shows the coverage of its loaded totals. Tap a row to correct its category. CSV import takes ISO dates and signed rupees, with negative expenses. Imported CSV history does not reconcile bank balances.
- **Plan** records dated commitments, expected income, savings progress, budgets, reserves and valuations. Save and Withdraw change the recorded goal balance without moving money between bank accounts. Enter only known loan terms for prepayment estimates. Simulation changes the ledger only after an explicit record action.
- **Ask Folio** uses a small local query grammar. Try “food spending last month”, “salary”, “card fees” or “upcoming shortfalls”. A missing match may reflect incomplete history or categories. Answers cannot initiate payments.
- **Wallet** retains the card deck, list, manual bills, NFC enrolment, statement archives and UPI handoff. Verify the payee in the selected payment app. Returning to Folio does not prove a payment succeeded.

## Synthetic screens

A [silent walkthrough](docs/walkthrough.gif) records nine Flutter test frames across the four tabs. The screenshots below were rendered by Flutter tests at 360 dp with reduced motion and invented records.

| Overview | Wallet | Insights |
| --- | --- | --- |
| ![Overview with cash calculation](docs/overview.png) | ![Card deck and payment controls](docs/wallet.png) | ![Cash runway and utilisation](docs/insights.png) |

## Development

Use Flutter stable with Dart 3.14.3 or a compatible newer SDK. Run these commands from the repository root.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test tool/standard_benchmark_test.dart
```

[AGENTS.md](AGENTS.md) reserves Android builds for Actions. The [workflow](.github/workflows/build.yml) separates checks, emulator testing, signed artifacts and public releases. Keep signing material out of source control.

See [privacy](PRIVACY.md), [security and licences](SECURITY.md), [contributing](CONTRIBUTING.md), [release and upgrade](RELEASE.md) and [changes](CHANGELOG.md).

Folio source is distributed under the [MIT licence](LICENSE). Third-party terms apply independently, including the PDF dependency. Local Inter uses the [SIL Open Font License](assets/fonts/OFL.txt).
