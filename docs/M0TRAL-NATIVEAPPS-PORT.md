# m0tral MiWatchNativeApps — pinned reference and S4 41 mm port plan

This branch vendors the upstream project as a Git submodule so the complete source, history, and MIT license remain intact.

- Upstream: https://github.com/m0tral/MiWatchNativeApps
- Pinned upstream commit: 7d04483df61849128c0512b89af45fa597c3d398
- Upstream branch at pin time: master
- Local submodule path: native/m0tral-nativeapps

## What the upstream project contains

1. NuttX relocatable ELF modules, loaded manually with `insmod`, inspected with `lsmod`, and unloaded with `rmmod`.
2. Constructor/destructor module lifecycle.
3. Xiaomi Package Manager registration through `g_packagemanager_api->install(app, pages, count)`.
4. App launcher integration: `app_launcher_add(app_id)` on MB10 Pro; Watch S3 refreshes its launcher app-info list and layout through separate helpers.
5. Xiaomi page descriptors and lifecycle callbacks.
6. LVGL 9 page UI, including a working calculator example.
7. System notifications through `lvx_notification_insert_message()`.
8. Deferred UI initialization using `lv_timer_create()` so Xiaomi UI APIs run on the LVGL thread rather than the NuttX shell thread.
9. Per-device/per-firmware symbol bindings, compile-time address assertions, linker scripts, toolchain tasks, and no-stdlib / no-ABI-helper checks.
10. Lua watchface launchers used as a convenient way to place the ELF module on the watch filesystem and issue the manual load command.

## What must be ported for this watch

Target: Xiaomi Watch S4 41 mm, M2502W1 / O63, Global, owner-reported HyperOS 3.2.76, 466x466.

The upstream project has bindings for Watch S3 and Smart Band 10 Pro only. It has no O63 / S4 41 mm platform directory. The MB10 Pro and Watch S3 app/page descriptor layouts differ, so neither can be assumed to match O63.

Port gates, in order:

1. Identify the exact O63 firmware build identifier and CPU/ABI from the actual firmware image or a device-side diagnostic.
2. Establish that this firmware exposes the NuttX module loader and accepts the same relocatable ELF ABI.
3. Determine the O63 LVGL version and safe UI-thread scheduling entry point.
4. Reverse-engineer/verify the O63 Package Manager and app/page descriptor layouts.
5. Verify the O63 launcher registration path and icon metadata.
6. Verify the O63 notification structure and insertion entry point.
7. Build a harmless hello module first; then register a test app; then add the TERMINAL UI.
8. Investigate reboot and post-boot autostart separately. Upstream modules are manually loaded and are lost after reboot; the upstream README describes autostart as future firmware work.

## Porting rules

- Do not copy S3 or MB10 Pro firmware addresses into an O63 binding file.
- Do not infer the app/page struct ABI from screen size or model naming.
- Keep unresolved symbol bindings as compile-time hard errors. No placeholder address may be callable.
- Do not invoke firmware UI functions from the shell thread; use a verified O63 UI-thread mechanism.
- Do not copy the upstream sample's call to `watchface_manager_delete_watchface()`: it deletes the current watchface and is unrelated to app installation.
- Do not trigger a reboot or alter boot scripts as part of the first registration test.
- Keep the existing working watchface/RPK path and rollback route untouched.

## Expected user-visible behavior after a successful port

The first native prototype should register TERMINAL in the Xiaomi Package Manager, add its icon to the system app launcher, and post a system notification. This is the behavior demonstrated by the upstream sample after its module is loaded. It does **not** reboot the watch by itself.

A separate, verified O63 boot/startup mechanism would be required to make registration survive reboot and to show a one-time "new app installed" notification after startup. Do not promise this until it is implemented and tested on the exact watch.

## Licensing

The upstream repository is MIT-licensed. The complete upstream repository is included as a submodule at the pinned commit; retain its LICENSE and attribution when building on it.
