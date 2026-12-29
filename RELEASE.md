# Standard installation and release

**Folio-v3.0.0.apk** is the preferred candidate for both supported ARM architectures. The smaller Folio-v3.0.0-arm64-v8a.apk and Folio-v3.0.0-armeabi-v7a.apk are ABI alternatives for the same app. Choose exactly one. Each package must have its own .apk.sha256 file.

## Verification and upgrade

Download the owner-generated Actions artifact for the commit listed in [STANDARD.md](STANDARD.md). Extract it into a new directory. Verify the appropriate checksum before using the APK.

```sh
sha256sum -c Folio-v3.0.0.apk.sha256
apksigner verify -Werr --verbose --print-certs Folio-v3.0.0.apk
aapt2 dump badging Folio-v3.0.0.apk
```

Check com.folio.finance, version 3.0.0, a larger installed version code and a SHA-256 signing certificate matching [v2 verification](https://github.com/kumarsujita6/folio/actions/runs/52480824150).

```
7825c6bad408d1dd4685514cb89bfe0c97104690cd10c656ccb7934a62a7503a
```

Although v2 used Flutter build number 17, its Android splits shipped as 1017 and 2017. The new base is 2019. Future builds must account for split offsets again. Keep a backup and compare counts, paid amounts, existing statement archives, bank balances and loan schedules after upgrading. Schema 10 converts legacy REAL currency to integer paise. Existing integer cycle amounts stay unchanged. A migrated database cannot be opened safely with a previous binary. Test on synthetic records first.

## Maintainers

An owner push to main builds signed APKs as Actions artifacts. For an isolated candidate build, run Build & Verify Folio APK manually against the reviewed candidate/standard-3.0.0 commit. The native_only input skips signing. The candidate job requires the repository owner and protected signing inputs. Check the workflow SHA, manifest, ABI inventory, zip alignment, both signature schemes and checksums. Never post credentials or generated signing files. Artifacts expire after 30 days.

Public publication requires separate explicit approval, successful validation, licensing clearance and device checks. Follow [AGENTS.md](AGENTS.md) only at that point. Never replace a previous release or tag. Stop immediately after pushing the annotated tag. No public release is requested for this candidate.
