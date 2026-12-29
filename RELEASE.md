# Folio Standard 3.0.0+2020

With flutter_motion_kit v0.3.0, Overview separates whole rupees from paise and adds four quick actions and a radial bill coverage gauge. The glass dock raises the active tab. Scrub the ruler slider or use the tactile keypad for custom payments and savings contributions. Select a payment source in the pocket carousel. A celebratory receipt shows updated progress after Folio records the entry. Savings contributions track money already set aside and leave bank balances unchanged.

## Choose a package

**Folio-v3.0.0.apk** is the default download for both supported ARM architectures. The smaller Folio-v3.0.0-arm64-v8a.apk and Folio-v3.0.0-armeabi-v7a.apk are ABI alternatives for the same app. Choose exactly one. Each package must have its own .apk.sha256 file.

## Verification and upgrade

Download the APK and its matching checksum from [Folio v3.0.0 on GitHub Releases](https://github.com/kumarsujita6/folio/releases/tag/v3.0.0) into the same directory. For a split APK, substitute its filename in each command.

```sh
sha256sum -c Folio-v3.0.0.apk.sha256
apksigner verify -Werr --verbose --print-certs Folio-v3.0.0.apk
aapt2 dump badging Folio-v3.0.0.apk
```

Check com.folio.finance, version 3.0.0, a version code higher than the installed one and a SHA-256 signing certificate matching [v2 verification](https://github.com/kumarsujita6/folio/actions/runs/52480824150).

```
7825c6bad408d1dd4685514cb89bfe0c97104690cd10c656ccb7934a62a7503a
```

Although v2 used Flutter build number 17, its Android splits shipped as 1017 and 2017. The new Android codes are 2020 for universal ARM, 3020 for armeabi-v7a and 4020 for arm64-v8a. If upgrading from a 3.0.0 candidate, choose the same APK variant to keep the version code increasing. Install over the existing app without clearing storage. Keep a backup and compare counts, paid amounts, existing statement archives, bank balances and loan schedules after upgrading. Schema 10 converts legacy REAL currency to integer paise. Existing integer cycle amounts stay unchanged. A migrated database cannot be opened safely with a previous binary. Test on synthetic records first.

## Maintainers

An owner push to main builds signed artifacts. Pushing the annotated v3.0.0 tag as the repository owner triggers publication after the verification, signing and emulator jobs pass. The workflow verifies checksums again before attaching all three APKs and their checksum files to the public release.

Keep signing credentials and generated keystores out of source control. Follow [AGENTS.md](AGENTS.md) and stop after pushing the annotated tag. Never replace an existing release or tag.
