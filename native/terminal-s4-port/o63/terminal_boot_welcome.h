#ifndef TERMINAL_O63_BOOT_WELCOME_H
#define TERMINAL_O63_BOOT_WELCOME_H

#ifdef __cplusplus
extern "C" {
#endif

#include "terminal_registration.h"

/*
 * This is a portable boot-time contract only. O63 must supply a verified
 * persistent marker, startup entry point, UI-thread dispatcher, and
 * full-screen UI implementation before it can be connected to the watch.
 */
typedef struct terminal_boot_welcome_ops {
    void *context;
    int (*schedule_ui_task)(void *context,
                            terminal_ui_task_fn task,
                            void *task_context);
    /* Return 1 when armed, 0 when not armed, negative on storage error. */
    int (*welcome_is_pending)(void *context);
    /* Render a real full-screen view, not a notification/toast. */
    int (*show_fullscreen_welcome)(void *context, const char *message);
    /* Clear the one-shot marker only after the view was shown successfully. */
    int (*clear_welcome_pending)(void *context);
} terminal_boot_welcome_ops_t;

typedef struct terminal_boot_welcome_session {
    const terminal_boot_welcome_ops_t *ops;
    int result;
    int completed;
} terminal_boot_welcome_session_t;

enum terminal_boot_welcome_result {
    TERMINAL_BOOT_WELCOME_SHOWN = 0,
    TERMINAL_BOOT_WELCOME_NOT_PENDING = 1,
    TERMINAL_BOOT_WELCOME_PENDING = 2,
    TERMINAL_BOOT_WELCOME_DISPLAY_FAILED = 3,
    TERMINAL_BOOT_WELCOME_STORAGE_FAILED = 4,
    TERMINAL_BOOT_WELCOME_INVALID = -1,
    TERMINAL_BOOT_WELCOME_SCHEDULE_FAILED = -2
};

/*
 * Call from a verified startup hook. All storage/UI operations are dispatched
 * to the UI thread. The welcome is one-shot: the marker is cleared only after
 * show_fullscreen_welcome succeeds. This function does not implement an O63
 * startup hook or any firmware-specific API.
 */
int terminal_handle_boot_welcome(const terminal_boot_welcome_ops_t *ops,
                                 terminal_boot_welcome_session_t *session);

#ifdef __cplusplus
}
#endif

#endif
