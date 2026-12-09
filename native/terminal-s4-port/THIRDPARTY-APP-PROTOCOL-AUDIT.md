# O63 third-party app protocol audit

## New finding

The O63 device catalog entry in OronBox identifies the exact model:

- PD ID: `24414`
- Model: `M2502W1`
- Product: `miwear.watch.o63`
- Device ID: `xmws441`
- Codename: `o63`
- Feature flags include `app_layout` and `thirdparty_app`

Source (OronBox, pinned source revision):
https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/xiaomi_device_catalog.dart

This is stronger than a generic S4-family assumption: the exact O63 catalog entry advertises third-party-app capability. It is still a community-maintained device capability table, not a Xiaomi ABI guarantee.

## Phone-to-watch installation protocol

OronBox implements a Xiaomi BLE protocol for installing third-party app packages:

1. Send `WearPacket_Type.THIRDPARTY_APP` with `PREPARE_INSTALL_APP`.
2. The request includes package name, version code and package size.
3. Transfer package bytes using MASS data type `thirdPartyApp = 64`.
4. Wait for `REPORT_INSTALL_RESULT`; success is `INSTALL_SUCCESS = 0`.

Sources:
- Protocol schema: https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/protos/xiaomi/wear_thirdparty_app.proto
- Installer implementation: https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/systems/install_system.dart
- MASS transfer type: https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/protocol/packet/mass_packet.dart

The same protocol exposes:
- `GET_INSTALLED_LIST = 0`
- `PREPARE_INSTALL_APP = 1`
- `REPORT_INSTALL_RESULT = 2`
- `REMOVE_APP = 3`
- `LAUNCH_APP = 4`

The app record includes package name, fingerprint, version code, removability and display name. Launch messages carry package identity/fingerprint plus a URI.

## Important boundary: this is not the watchface START API

The inspected OronBox code runs on the phone side and sends BLE protocol packets to the watch. It proves that a phone companion can install, enumerate, remove and launch supported third-party app packages on devices using this protocol.

It does **not** prove that a Lua watchface can:
- issue these BLE packets itself;
- call the phone companion's app-install function;
- invoke the app launch URI through a supported Lua API;
- install a package locally from its face-private storage;
- register a persistent native ELF module or alter post-boot startup.

The user's successful RPK installation through Notify is consistent with this phone-to-watch package route. The RPK UI rendering issue is a separate app/runtime compatibility issue; it does not invalidate the existence of the installation transport.

## What this changes for TERMINAL

The native-app registration route should no longer be treated as the only possible route to a standalone launcher entry. There is a concrete package-install protocol for third-party apps on the exact O63 catalog entry. The next implementation should therefore separate two deliverables:

1. **Standalone TERMINAL package:** build and validate the correct Vela package/runtime and its launcher entry using the supported third-party-app package route.
2. **Watchface START handoff:** find a documented, O63-tested mechanism for the Lua face to hand off to that installed app. No supported Lua-to-app launch API has yet been verified.

The phone-side protocol may support install/launch from a companion app, but that is not equivalent to the user's requested watchface-only START flow. Do not silently substitute one for the other.

## Safe implementation rules

- Do not use shell commands, raw memory writes, guessed Lua exports, or boot scripts as a shortcut.
- Do not send undocumented BLE packets from the watchface.
- Do not treat the device catalog feature flag as proof that every firmware region/build accepts every package.
- Keep package install, installed-list verification and launch as separate observable stages.
- Preserve the existing working watchface until the handoff API is verified.


## Follow-up: exact OronBox install/launch implementation (pinned revision)

Inspected the implementation files at OronBox revision `ca4b604c8a7b211dc53c821e541fb77c550d6842`:

- `XiaomiInstallSystem.installApp(Uint8List packageBytes, {String? packageName, ...})` sends `THIRDPARTY_APP / PREPARE_INSTALL_APP`, checks `PrepareStatus.READY`, transfers the RPK bytes through `MassDataType.thirdPartyApp` (value 64), waits for `REPORT_INSTALL_RESULT`, and refreshes the installed-app list.
- `XiaomiInfoSystem.fetchInstalledApps()` separately queries the system app list using `GET_ORDERED_APP_LIST`; this is not the same as the third-party package list.
- `XiaomiThirdpartyAppSystem.launchApp(ThirdpartyAppInfo app, String page)` sends `LAUNCH_APP` with package name, fingerprint and URI.
- `XiaomiThirdpartyAppSystem.uninstallApp(...)` sends `REMOVE_APP`.

Pinned source files:
- https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/systems/install_system.dart
- https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/systems/info_system.dart
- https://github.com/OronCanopy/OronBox/blob/ca4b604c8a7b211dc53c821e541fb77c550d6842/lib/src/device/xiaomi/systems/thirdparty_app_system.dart

### Integration caveats before writing a companion

- OronBox's current `installApp` implementation uses a hard-coded protocol `versionCode = 114514`; it does not parse the Vela manifest's `versionCode`. A companion must not assume these values are interchangeable.
- Launch requires the package fingerprint from the installed third-party-app record. A package name alone is insufficient.
- The package-launch URI is a separate argument; the existing prototype's route `hap://app/com.terminal.watch.terminal/pages/index/index` has not yet been validated against an actual O63 install record.
- `fetchInstalledApps()` reads the ordered system launcher list. A separate third-party-app inventory response is required to verify package installation and obtain its fingerprint.
- The OronBox implementation proves a phone-side protocol path in that codebase, but it does not expose a Lua watchface callback or an API for a watchface to invoke the phone-side installer.

### Concrete next implementation slice

A phone-side companion can be built around the OronBox Xiaomi device systems with this observable sequence:

1. Connect to the paired O63 through the supported BLE session.
2. Read device model/firmware and reject an unrecognized device rather than guessing.
3. Read the third-party installed-app inventory.
4. Install the selected TERMINAL RPK and wait for an explicit `INSTALL_SUCCESS`.
5. Re-read installed-app inventory and verify exact package name plus fingerprint.
6. Launch using the fingerprint and a route confirmed by the package/runtime.
7. Keep uninstall as a rollback action.

This is a distinct phone-initiated installation path. It does not satisfy the watchface-only START flow until a documented watchface-to-phone handoff is found. No phone companion has been built or tested on the user's watch yet.
