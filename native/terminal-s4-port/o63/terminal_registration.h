#ifndef TERMINAL_O63_REGISTRATION_H
#define TERMINAL_O63_REGISTRATION_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct terminal_app_spec {
    uint16_t app_id;          /* Assign only after verifying O63's app registry. */
    uint16_t page_id;
    const char *package_name;
    const char *display_name;
    const char *icon_path;
} terminal_app_spec_t;

/*
 * Platform adapter contract. Every callback must be implemented from
 * firmware evidence for the exact O63 build. No S3/MB10 addresses or structs.
 */
typedef struct terminal_platform_ops {
    void *context;
    int (*find_app)(void *context, uint16_t app_id);
    int (*install_app)(void *context, const terminal_app_spec_t *spec);
    int (*refresh_launcher)(void *context);
    int (*post_install_notification)(void *context,
                                     const terminal_app_spec_t *spec);
    int (*reboot_watch)(void *context);
} terminal_platform_ops_t;

enum terminal_registration_result {
    TERMINAL_REGISTRATION_OK = 0,
    TERMINAL_REGISTRATION_ALREADY_PRESENT = 1,
    TERMINAL_REGISTRATION_PARTIAL = 2,
    TERMINAL_REGISTRATION_REBOOT_FAILED = 3,
    TERMINAL_REGISTRATION_INVALID = -1,
    TERMINAL_REGISTRATION_LOOKUP_FAILED = -2,
    TERMINAL_REGISTRATION_INSTALL_FAILED = -3
};

/*
 * Order: lookup -> install/register -> launcher refresh -> notification ->
 * reboot. Reboot is invoked only after all preceding operations succeed.
 * This is a portable state machine, not an O63 firmware adapter.
 */
int terminal_register_app(const terminal_platform_ops_t *ops,
                          const terminal_app_spec_t *spec);

#ifdef __cplusplus
}
#endif

#endif
