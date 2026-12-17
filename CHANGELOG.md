# Changelog

## 1.0.0 — 2026-12-17

### Added

- Initial Vector / LSPosed module for Crédit Mutuel (`com.cm_prod.bad`
  `V13.30.1.03629`).
- Neutralises the DexGuard security state factory `o.aea.aUx(...)` so the
  app stays in its normal `root=false`, `tamper=false`, `emulator=false`
  state.
- Suppresses the silent ACRA report sent by `o.adW$Aux.AUx(o.adZ, long)`
  (`DEVICE_ROOTED` / `DEXGURD50140`).
- Scoped to the Crédit Mutuel process only; root remains visible to other
  apps and Play Integrity is untouched.

### Notes

- Verified on Android 17 / SDK 37 with Vector 2.2, including persistence
  across a full reboot.
- Obfuscated class names are tied to the listed app version and may change
  after an app update.
