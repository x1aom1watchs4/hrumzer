# TERMINAL WATCH OS — native S4 41 mm port

Target: Xiaomi Watch S4 41 mm, M2502W1 / O63, 466×466.
Owner-reported software: HyperOS 3.2.76; Mi Fitness region Russia; update reported on 2026-06-01.
The Mi Fitness region is not proof of the watch firmware's internal region/channel. Exact firmware fingerprint remains unknown.

The complete m0tral native-module reference is pinned as a Git submodule at `../m0tral-nativeapps`. Its source and MIT license are kept intact; see `.gitmodules` and `docs/M0TRAL-NATIVEAPPS-PORT.md`.

## Port status

- [x] Preserve the working Lua watchface as the existing safe entry point.
- [x] Pin the complete upstream m0tral native-module project without claiming its S3/MB10 binaries support O63.
- [x] Add CI that checks out the submodule recursively and verifies the upstream source/license.
- [x] Record m0tral's native Groq app support for classic Xiaomi Watch S4 (Global 5.4.2 / China 3.201.79) as a platform precedent; see GROQ-S4-REFERENCE.md.
- [x] Audit the public m0tral HyperOS app samples and WatchSDK; neither currently exposes the classic-S4 Groq implementation or an O63 native ABI.
- [x] Keep Watch S3 as the primary **public native-module source-code donor** because the Groq implementation itself is not present in the public repositories inspected; see PORT-SELECTION.md.
- [x] Implement and host-test a firmware-independent TERMINAL registration flow in o63/terminal_registration.c.
- [x] Refactor registration to dispatch Package Manager/UI operations through a platform UI-thread scheduler, following the m0tral S3 LVGL-timer pattern; see [S3-REFERENCE-PORT-MAP.md](S3-REFERENCE-PORT-MAP.md).
- [x] Expand host tests to cover lookup/install failures, launcher/notification partial failures, invalid inputs, idempotency, and reboot ordering.
- [x] Add a portable contract that arms a one-shot post-boot welcome before reboot and displays `Привет, TERMINAL!` through a full-screen UI callback after startup; host-test success, retry, and one-shot behavior.
- [x] Audit the public m0tral native source for reboot, persistent-storage, startup, and UI APIs; record why these do not yet establish an O63 adapter in [POST-BOOT-WELCOME-AND-REBOOT-EVIDENCE.md](o63/POST-BOOT-WELCOME-AND-REBOOT-EVIDENCE.md).
- [x] Record target identity and explicit evidence gaps in O63-FACTS-AND-NEXT-TEST.md.
- [x] Audit the Lua START/shell-command precedent, distinguish persistent Emoji Fix from reboot-volatile native modules, and document reboot gates in START-REBOOT-RESEARCH.md.
- [x] Add a separate evidence-vs-inference audit of the Emoji Fix carrier mechanism in EMOJI-FIX-MECHANISM-AUDIT.md.
- [x] Audit the Lua watchface storage lifetime: face-local files are removed with the carrier face, so they cannot provide TERMINAL persistence.
- [x] Record that shell execution is an undocumented, blocking capability in the community reference and is not an approved O63 installer path.
- [x] Record Xiaomi's official statement that third-party apps are not supported on the S4 family as a stock feature; this project is an unsupported research port.
- [x] Add a read-only Lua module availability probe based on the published S4 41 mm Vela compatibility table; see [probes/README.md](probes/README.md).
- [x] Run the read-only module/export inventory on the actual watch; record module names and exported keys only (not native ABI signatures).
- [ ] Identify the exact firmware build fingerprint and CPU/ELF ABI from a trustworthy device/firmware report.
- [ ] Verify the O63 NuttX module loader and relocation behavior.
- [ ] Verify O63 LVGL version and UI-thread dispatch mechanism.
- [ ] Verify Package Manager app/page ABI and launcher registration.
- [ ] Verify the system notification API and payload.
- [ ] Build and test a harmless native diagnostic module.
- [ ] Register a minimal TERMINAL app and verify it appears in the launcher.
- [ ] Verify a supported, documented post-boot extension mechanism for this exact firmware.
- [ ] Only then evaluate persistent startup registration and a one-time install notification.

## START and reboot research

See [START-REBOOT-RESEARCH.md](START-REBOOT-RESEARCH.md), [EMOJI-FIX-MECHANISM-AUDIT.md](EMOJI-FIX-MECHANISM-AUDIT.md), and [START-HANDOFF-EVIDENCE-AUDIT.md](START-HANDOFF-EVIDENCE-AUDIT.md) for the source audit. Key distinction: m0tral's S4 41 mm Emoji Fix is reported to persist after a watchface-triggered reboot, while the public native Calculator module is explicitly lost after reboot. Neither mechanism provides a verified O63 implementation for TERMINAL. Lua face-local storage is deleted with the carrier face, so it is not a solution for a standalone app. Xiaomi's official S4 FAQ lists third-party apps as unsupported stock functionality. No automatic reboot or startup modification has been added.

## Third-party app installation protocol

A source-level audit of OronBox's exact O63 device entry (PD ID 24414 / M2502W1) confirms the `thirdparty_app` feature flag and a phone-side BLE install/launch protocol. The pinned implementation exposes `installApp`, installed-app inventory, fingerprint-based `launchApp`, and uninstall. Exact source calls and caveats are recorded in [THIRDPARTY-APP-PROTOCOL-AUDIT.md](THIRDPARTY-APP-PROTOCOL-AUDIT.md).

This is a concrete route for a phone companion to install and launch a standalone Vela package. It is not a watchface Lua API and does not yet connect the existing START touch handler to the phone. No companion app has been implemented or tested on the owner's watch. The current Quick App RPK is a verified package build, not a verified O63 runtime install.


## O63 ABI evidence

See [O63-ABI-EVIDENCE-MATRIX.md](o63/O63-ABI-EVIDENCE-MATRIX.md) for the separation between confirmed model identity, owner-reported UI version, and still-unknown native ABI details. No O63 CPU/ELF ABI, Package Manager descriptor layout, notification signature, or startup hook is currently verified. The native adapter remains blocked rather than filled with guessed bindings.

## Post-boot welcome and reboot evidence

See [POST-BOOT-WELCOME-AND-REBOOT-EVIDENCE.md](o63/POST-BOOT-WELCOME-AND-REBOOT-EVIDENCE.md). The portable state machine calls abstract callbacks in the requested order, but the public m0tral S3/MB10 Pro source inspected does not document a general reboot API, persistent marker, or post-boot startup hook. The Mi Fitness Mod reboot menu is a phone-side control and is not callable from the watchface based on current evidence. No automatic reboot or full-screen welcome is enabled on O63.

## Registration core

The O63 folder contains a portable registration state machine and host tests. It captures and host-tests the intended order: schedule on UI thread → check app ID → install/register → refresh launcher → post the install notification → reboot. Tests cover both immediate and deferred UI dispatch. Reboot is never called for an already-registered app or after a partial failure. All firmware-specific work remains delegated to a future O63 adapter. This is not yet a watch-loadable ELF and does not register anything on the watch. The app ID and ABI adapter must be verified before target integration. The host test uses a dummy app ID solely for test assertions; it is not a real or safe app ID for the watch.

## Post-boot welcome status

The portable registration sequence now requires the platform adapter to persist a one-shot welcome marker containing `Привет, TERMINAL!` before reboot. A separate boot-time orchestration contract checks that marker, requests a full-screen view on the UI thread, and clears the marker only after the view is shown successfully. This is host-tested orchestration only. O63 still has no verified persistent store, startup hook, UI-thread dispatcher, or full-screen overlay implementation, so the greeting is not yet wired to the physical watch and must not be described as working there.

## Autostart status

**Not implemented.** The upstream native-module examples load modules manually; app registration alone does not make a module persistent. No verified O63/HyperOS 3.2.76 startup hook or supported third-party autostart registration has been established.

This port deliberately does not install boot scripts, replace startup components, or trigger a reboot. A guessed startup hook could leave the watch unable to start normally or make recovery difficult. The existing watchface and its rollback path remain unchanged.

## Porting rules

- Never reuse Watch S3 or MB10 Pro firmware addresses on O63.
- Never infer app/page structures from model names, screen dimensions, or another firmware.
- Keep unknown ABI bindings unavailable; do not add callable placeholder addresses.
- Do not call Xiaomi UI APIs from an unverified thread.
- Do not include upstream sample code that deletes the current watchface.
- Do not attempt persistence or reboot until the native app works in a reversible, manually launched test.

## Build check

The workflow `.github/workflows/s4-native-port-readiness.yml` verifies that the pinned upstream source and license are present and compiles/runs the portable host test. It is a source-integrity and host-logic check only; it does not claim to compile or install an O63 native app.
