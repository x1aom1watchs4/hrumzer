#include "terminal_registration.h"

static int spec_is_valid(const terminal_app_spec_t *spec)
{
    return spec != 0 &&
           spec->app_id != 0 &&
           spec->package_name != 0 && spec->package_name[0] != '\0' &&
           spec->display_name != 0 && spec->display_name[0] != '\0' &&
           spec->icon_path != 0 && spec->icon_path[0] != '\0';
}

int terminal_register_app(const terminal_platform_ops_t *ops,
                          const terminal_app_spec_t *spec)
{
    int found;

    if (ops == 0 || !spec_is_valid(spec) ||
        ops->find_app == 0 || ops->install_app == 0 ||
        ops->refresh_launcher == 0 ||
        ops->post_install_notification == 0 ||
        ops->reboot_watch == 0) {
        return TERMINAL_REGISTRATION_INVALID;
    }

    found = ops->find_app(ops->context, spec->app_id);
    if (found < 0) {
        return TERMINAL_REGISTRATION_LOOKUP_FAILED;
    }
    if (found > 0) {
        /* Do not reboot repeatedly if TERMINAL is already registered. */
        return TERMINAL_REGISTRATION_ALREADY_PRESENT;
    }

    if (ops->install_app(ops->context, spec) != 0) {
        return TERMINAL_REGISTRATION_INSTALL_FAILED;
    }

    /* Installation is committed; do not reboot on a partial UI/notice failure. */
    if (ops->refresh_launcher(ops->context) != 0) {
        return TERMINAL_REGISTRATION_PARTIAL;
    }
    if (ops->post_install_notification(ops->context, spec) != 0) {
        return TERMINAL_REGISTRATION_PARTIAL;
    }
    if (ops->reboot_watch(ops->context) != 0) {
        return TERMINAL_REGISTRATION_REBOOT_FAILED;
    }

    return TERMINAL_REGISTRATION_OK;
}
