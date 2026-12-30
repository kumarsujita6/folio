# Folio 4.0.0+5000

Folio 4.0 brings hardened local alert parsing and multi-fact extraction, shared diagnostics/review/scanner decisions, stable digest-keyed batch review with inline editing, durable partial/full reversal and carry-forward reconciliation, a unified bill calendar (cards, EMIs, and monthly/quarterly/annual commitments), cross-family missing bill watch, adjacent-date SMS/PDF duplicate detection, enhanced privacy controls, and refreshed Overview and Wallet screens.

## Installation

[Folio v4.0.0 on GitHub Releases](https://github.com/kumarsujita6/folio/releases/tag/v4.0.0) provides one SMS-enabled **Folio-v4.0.0-arm64-v8a.apk** for 64-bit ARM Android (`arm64-v8a`) only. Download both the APK and its matching `.sha256` file into the same directory.

Build **5000** targets 64-bit ARM devices (`arm64-v8a`) and is strictly higher than prior single-APK (`2024`) and split-APK (`3021` / `4021`) version codes. Verify package name, signing certificate, ABI, and installed version before upgrading. Never uninstall or clear app storage to force an update. Export an encrypted `.folio` backup first and keep the passphrase offline.

## Verification and upgrade

```sh
sha256sum -c Folio-v4.0.0-arm64-v8a.apk.sha256
apksigner verify -Werr --verbose --print-certs Folio-v4.0.0-arm64-v8a.apk
aapt2 dump badging Folio-v4.0.0-arm64-v8a.apk
```

Confirm:
- Package: `com.folio.finance`
- Version: `4.0.0` (version code `5000`)
- ABI: `arm64-v8a` only
- Signing certificate SHA-256:

```
7825c6bad408d1dd4685514cb89bfe0c97104690cd10c656ccb7934a62a7503a
```

After upgrading, compare your bank balances, card billing cycles, payment history, statements, and loan schedules. Review any pending alerts or carry-forward conflicts flagged in Wallet and Discover.

## Supported scope and limitations

- Offline-first templates include HDFC, SBI / SBI Card, ICICI, Axis, Kotak, IDFC, BOB, PNB, Canara, Union, Federal, IOB, IPPB, Amex, IndusInd, plus local review hints for electricity (TPSODL / Odisha DISCOMs), mobile/broadband (Jio, Airtel, BSNL), insurance (PLI, RPLI, LIC), SIP/RD, subscriptions, rent/fees, loan EMIs, and NACH/ECS/AutoPay mandates.
- Ambiguous, incomplete, or negated messages are held for manual review instead of guessing amounts or settling bills automatically.
- Live SMS delivery and notification timing depend on Android OS power controls, lock state, and granted permissions.
- No accuracy percentage is claimed for real-world phones; verify extracted amounts and dates before confirming.

## Maintainers

Keep `.github/workflows/build.yml` version checks, artifact name, and publication tag aligned with `pubspec.yaml`. An owner push to `main` builds the signed artifact; pushing annotated tag `v4.0.0` triggers publication only after verification, signing, manifest privacy, and emulator checks pass. Keep credentials and keystores outside Git and follow [AGENTS.md](AGENTS.md).
