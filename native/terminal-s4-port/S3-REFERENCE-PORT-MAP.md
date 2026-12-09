# m0tral Watch S3 → TERMINAL O63 port map

This document records the concrete source-level mapping from the pinned
m0tral Watch S3 implementation to the portable TERMINAL registration layer.
It is an architecture port, not a claim that S3 firmware bindings work on O63.

Reference:
- Upstream commit: `7d04483df61849128c0512b89af45fa597c3d398`
- Source: `native/m0tral-nativeapps/WatchS3/watchs3_app.c`
- S3 platform declarations: `native/m0tral-nativeapps/platform/watchs3/fw_2.6.0/`

## What is being carried over

| S3 behavior | TERMINAL abstraction | O63 status |
|---|---|---|
| `__attribute__((constructor))` starts setup | installer entry point | Not connected to Lua START |
| `lv_timer_create(...)` defers setup | `schedule_ui_task` | O63 dispatcher unknown |
| `app_lookup(CALC_APP_ID)` | `find_app` | O63 Package Manager ABI unknown |
| `g_packagemanager_api->install(...)` | `install_app` | O63 descriptor ABI unknown |
| S3 launcher list reload/layout update | `refresh_launcher` | S3 internals intentionally not copied |
| `lvx_notification_insert_message` | `post_install_notification` | O63 notification ABI unknown |
| Native module is manually loaded | separate loader/installer concern | O63 ELF ABI and loader unknown |

The portable C state machine now dispatches all package-manager/UI operations
through `schedule_ui_task`. Its tests cover both synchronous and deferred
dispatch, matching the important S3 design constraint that Xiaomi UI calls
must not run directly on the shell thread.

## What is deliberately excluded

The S3 sample deletes the currently active carrier watchface using
`watchface_manager_delete_watchface` and resets the watchface manager. This
is destructive and is not part of TERMINAL's desired behavior. It is not
ported.

No S3 app/page structure, firmware address, symbol offset, notification
payload layout, launcher linked-list operation, CPU flag, or ELF import is
treated as an O63 definition.

## Important limitation: reboot persistence

The public S3 calculator is installed through a watchface and appears in the
launcher, but m0tral explicitly states that it disappears after reboot and
must be installed again. The native module is manually loaded with
`insmod`. Therefore this S3 implementation is a reference for the
in-session registration sequence only. It does not solve TERMINAL's required
post-reboot persistence.

## Next O63 gates

1. Obtain an exact firmware fingerprint and CPU/ELF ABI for M2502W1/O63.
2. Verify whether O63 supports the same relocatable-module model.
3. Identify an O63-specific, safe UI-thread dispatcher.
4. Verify Package Manager app/page descriptors and launcher refresh.
5. Verify notification and reboot interfaces independently.
6. Establish a supported persistent app installation/registration path.
7. Only then connect the existing START watchface.

Until those gates are met, this branch contains no O63 native adapter and no
watch-loadable installer. No firmware address or startup hook is guessed.
