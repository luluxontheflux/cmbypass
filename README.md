# CMBypass

A Vector / LSPosed module that lets the **Crédit Mutuel** Android app
(`com.cm_prod.bad`) start on a rooted device by neutralising its DexGuard
root check.

## How it works

DexGuard injects a security state factory into the app. When it detects root,
tamper or an emulator, it calls `o.aea.aUx(...)` to update the global state
and then reports the detection through `o.adW$Aux.AUx(o.adZ, long)` (sent to
ACRA as `DEVICE_ROOTED` / `DEXGURD50140`).

CMBypass hooks two methods in the app process only:

- `o.aea.aUx(o.aea, boolean, boolean, boolean, int, Object)` — returns the
  previous state instead of the detected one, so `root`, `tamper` and
  `emulator` stay `false`.
- `o.adW$Aux.AUx(o.adZ, long)` — swallows the detection report.

Nothing is hidden globally: Play Integrity and other apps still see the
device as-is. No app data is modified or cleared.

## Prerequisites

- Android 8.0+ (API 26+)
- Root with **Vector** (LSPosed fork) or LSPosed
- Crédit Mutuel app `V13.30.1.03629` (other versions may use different
  obfuscated class names and require updating the hooks)
- No Frida server or other instrumentation tool running

CMBypass only neutralises the app's own DexGuard root check. It does **not**
hide root globally, so Play Integrity and the device certification check still
need a working root-hiding stack. The module was validated on a device running
the following combination (Play Integrity **3/3** and Play Store device
**certified**):

| Module | Tested version | Role |
|---|---|---|
| [Vector](https://github.com/JingMatrix/Vector) | v2.2 (3080) | Xposed/LSPosed framework that loads CMBypass |
| [Meow Zygisk (ReZygisk)](https://github.com/PerformanC/ReZygisk) | v4 | Zygisk implementation required by the Zygisk modules below |
| [Zygisk Assistant](https://github.com/snake-4/Zygisk-Assistant) | v2.1.4 | Hides root and Zygisk artifacts from apps |
| [Tricky Store (OSS)](https://github.com/beakthoven/TrickyStoreOSS) | v3.1.0 | Key attestation / bootloader state spoofing |
| [Integrity Box](https://github.com/MeowDump/Integrity-Box) | v53 (aggressive mode) | Play Integrity Fix profile, device certification and related spoofing |
| [HMA-OSS](https://github.com/frknkrc44/HMA-OSS) | oss-179 | Hides the app list and root-related packages from target apps |

Equivalent modules may work (for example Zygisk Next instead of Meow Zygisk,
or another Play Integrity Fix fork if you are not using Integrity Box), but
this exact stack is what was tested. Shamiko is an alternative to Zygisk
Assistant; it was installed but disabled during testing, so do not run both
root-hiding modules at once. Keep the modules updated and make sure
root-hiding/denylist settings match your setup before blaming CMBypass.

## Installation

1. Download `cmbypass.apk` from the latest GitHub release.
2. Install the APK.
3. Open Vector / LSPosed, enable **CMBypass**.
4. Add **Crédit Mutuel** (`com.cm_prod.bad`) to the module scope.
5. Force-stop Crédit Mutuel, then launch it normally.

The module only activates inside `com.cm_prod.bad`. It stays enabled across
reboots once scoped.

## Building from source

Requirements: JDK 17+, Android SDK build-tools and a platform (`android-36`
or newer), plus `zip`.

```bash
git clone https://github.com/luluxontheflux/cmbypass
cd cmbypass
./build.sh
```

The APK is written to `dist/cmbypass.apk`.

The Xposed API classes under `stubs/` are compile-only stubs; they are **not**
included in the DEX. Only `com.cmbypass.*` is packaged, so Vector's legacy
bridge provides the real `de.robv.android.xposed.*` classes at runtime.

To create a release locally:

```bash
./release.sh
git tag v1.0.0
git push origin v1.0.0
```

The GitHub Actions workflow builds and publishes the APK for tags matching
`v*`. For a stable signing key on CI, configure the secrets
`KEYSTORE_BASE64`, `KEYSTORE_PASS`, `KEY_ALIAS` and `KEY_PASS`; otherwise the
workflow uses an ephemeral debug key.

## Compatibility

Tested on Android 17 / SDK 37 with Vector 2.2 and Crédit Mutuel
`V13.30.1.03629`. A banking app update can rename the obfuscated classes or
change the checks, which breaks the hooks until they are updated. The app may
also add new checks that this module does not cover yet.

## Troubleshooting

**The app still shows the root screen:**
- Check that CMBypass is enabled and that `com.cm_prod.bad` is in its scope.
- Force-stop the app completely before launching it again.
- Check Vector/LSPosed logs for `CMBypass: failed to hook ...` errors.

**The app crashes at launch:**
- Disable CMBypass and check the module log; the hooks target a specific app
  version and may not match a different build.

## AI disclosure

Parts of this module were written with the help of an AI assistant
(**DeepSeek V4.1 Flash**, through OpenCode). I'm stating it openly so that
users, contributors and reviewers know exactly what they are getting.

The bypass was tested on a real device against the app version listed above,
and I remain responsible for the code, its behaviour and its maintenance.

## License

MIT License - see LICENSE file for details.

## Credits

- [Vector](https://github.com/JingMatrix/Vector) / [LSPosed](https://github.com/LSPosed/LSPosed)
- [DeepSeek V4.1 Flash](https://deepseek.com) - AI assistant used during development (see [AI disclosure](#ai-disclosure))
