# Folio 3.0.2+2022

Overview now shows rolling INR balances, recent activity and bill coverage based on known balances. Use the calculator or ruler for custom amounts, select a payment account in the wallet picker and review the receipt after recording a transaction. Saving and withdrawing from a goal updates progress without changing bank balances.

## Installation

[Folio v3.0.2 on GitHub Releases](https://github.com/kumarsujita6/folio/releases/tag/v3.0.2) provides one SMS-enabled **Folio-v3.0.2.apk** for arm64-v8a and armeabi-v7a. Download it and its matching checksum into the same directory.

**Check your installed version first.** The universal v3.0.1 APK uses code 2021 and can update in place to 2022. The v3.0.x split APKs have higher version codes, including 3021 and 4021 for v3.0.1. If you installed a split APK, keep it until a higher-code release is available. Uninstalling or clearing storage can erase your local ledger.

## Verification and upgrade

```sh
sha256sum -c Folio-v3.0.2.apk.sha256
apksigner verify -Werr --verbose --print-certs Folio-v3.0.2.apk
aapt2 dump badging Folio-v3.0.2.apk
```

Check com.folio.finance, version 3.0.2, version code 2022 and a SHA-256 signing certificate matching [v2 verification](https://github.com/kumarsujita6/folio/actions/runs/52480824150).

```
7825c6bad408d1dd4685514cb89bfe0c97104690cd10c656ccb7934a62a7503a
```

Before updating, export an encrypted backup and keep the passphrase offline. After updating, compare your balances, payment history, statements and loan schedules.

## Maintainers

Keep the workflow version checks, artifact name and publication tag in sync with pubspec.yaml.

An owner push to main builds the signed artifact. The annotated release tag triggers publication after verification, signing and emulator checks pass. The workflow verifies the checksum again before attaching both files.

Keep signing credentials and generated keystores out of source control. Follow [AGENTS.md](AGENTS.md) and stop after pushing the annotated tag. Never replace an existing release or tag.
