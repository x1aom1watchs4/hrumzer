#ifndef TERMINAL_O63_REGISTRATION_H
#define TERMINAL_O63_REGISTRATION_H

#ifdef __cplusplus
extern "C" {
#endif

#define TERMINAL_POST_BOOT_WELCOME_TEXT "Привет, TERMINAL!"

typedef struct terminal_app_spec {
    unsigned short app_id; /* Assign only after exact O63 ABI verification. */
    unsigned short page_id;
    const char *package_name;
    const char *display_name;
    const char *icon_path;
} terminal_app_spec_t;

typedef void (*terminal_ui_task_fn)(void *task_context);

/*
 * Every operation except schedule_ui_task is called from the scheduled UI
 * task. The O63 adapter must implement this dispatcher using a verified
 * UI-thread mechanism; m0tral's S3 example uses an LVGL timer.
 */
typedef struct terminal_platform_ops {
    void *context;
    int (*schedule_ui_task)(void *context,
                            terminal_ui_task_fn task,
                            void *task_context);
    int (*find_app)(void *context, unsigned short app_id);
    int (*install_app)(void *context, const terminal_app_spec_t *spec);
    int (*refresh_launcher)(void *context);
    int (*post_install_notification)(void *context,
                                     const terminal_app_spec_t *spec);
    /*
     * Persist a one-shot welcome marker/message for the next boot. This must
     * use a verified persistent store, not carrier-face-local storage.
     */
    int (*arm_post_boot_welcome)(void *context, const char *message);
    int (*reboot_watch)(void *context);
} terminal_platform_ops_t;

/*
 * Caller-owned session must remain alive until completed becomes non-zero.
 * The spec and ops objects must also outlive the scheduled task.
 */
typedef struct terminal_registration_session {
    const terminal_platform_ops_t *ops;
    const terminal_app_spec_t *spec;
    int result;
    int completed;
} terminal_registration_session_t;

enum terminal_registration_result {
    TERMINAL_REGISTRATION_OK = 0,
    TERMINAL_REGISTRATION_ALREADY_PRESENT = 1,
    TERMINAL_REGISTRATION_PENDING = 2,
    TERMINAL_REGISTRATION_PARTIAL = 3,
    TERMINAL_REGISTRATION_REBOOT_FAILED = 4,
    TERMINAL_REGISTRATION_INVALID = -1,
    TERMINAL_REGISTRATION_SCHEDULE_FAILED = -2,
    TERMINAL_REGISTRATION_LOOKUP_FAILED = -3,
    TERMINAL_REGISTRATION_INSTALL_FAILED = -4
};

/*
 * Schedules the registration sequence on the platform UI thread.
 * Sequence in that context:
 * lookup -> install/register -> launcher refresh -> install notification
 * -> persist one-shot boot welcome -> reboot.
 * Reboot is reached only if all preceding operations succeed.
 *
 * Returns PENDING when the dispatcher accepted asynchronous work. A test
 * dispatcher may execute synchronously, in which case the final result is
 * returned directly. This is portable orchestration, not an O63 adapter.
 */
int terminal_register_app(const terminal_platform_ops_t *ops,
                          const terminal_app_spec_t *spec,
                          terminal_registration_session_t *session);

#ifdef __cplusplus
}
#endif

#endif
