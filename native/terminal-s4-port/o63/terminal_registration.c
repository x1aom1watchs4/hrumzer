#include "terminal_registration.h"

static int spec_is_valid(const terminal_app_spec_t *spec)
{
    return spec != 0 &&
           spec->app_id != 0 &&
           spec->package_name != 0 && spec->package_name[0] != '\0' &&
           spec->display_name != 0 && spec->display_name[0] != '\0' &&
           spec->icon_path != 0 && spec->icon_path[0] != '\0';
}

static void registration_ui_task(void *task_context)
{
    terminal_registration_session_t *session =
        (terminal_registration_session_t *)task_context;
    const terminal_platform_ops_t *ops = session->ops;
    const terminal_app_spec_t *spec = session->spec;
    int found;

    found = ops->find_app(ops->context, spec->app_id);
    if (found < 0) {
        session->result = TERMINAL_REGISTRATION_LOOKUP_FAILED;
        session->completed = 1;
        return;
    }
    if (found > 0) {
        session->result = TERMINAL_REGISTRATION_ALREADY_PRESENT;
        session->completed = 1;
        return;
    }

    if (ops->install_app(ops->context, spec) != 0) {
        session->result = TERMINAL_REGISTRATION_INSTALL_FAILED;
        session->completed = 1;
        return;
    }

    if (ops->refresh_launcher(ops->context) != 0 ||
        ops->post_install_notification(ops->context, spec) != 0 ||
        ops->arm_post_boot_welcome(ops->context,
                                   TERMINAL_POST_BOOT_WELCOME_TEXT) != 0) {
        session->result = TERMINAL_REGISTRATION_PARTIAL;
        session->completed = 1;
        return;
    }

    session->result = ops->reboot_watch(ops->context) == 0
        ? TERMINAL_REGISTRATION_OK
        : TERMINAL_REGISTRATION_REBOOT_FAILED;
    session->completed = 1;
}

int terminal_register_app(const terminal_platform_ops_t *ops,
                          const terminal_app_spec_t *spec,
                          terminal_registration_session_t *session)
{
    if (ops == 0 || !spec_is_valid(spec) || session == 0 ||
        ops->schedule_ui_task == 0 || ops->find_app == 0 ||
        ops->install_app == 0 || ops->refresh_launcher == 0 ||
        ops->post_install_notification == 0 ||
        ops->arm_post_boot_welcome == 0 || ops->reboot_watch == 0) {
        return TERMINAL_REGISTRATION_INVALID;
    }

    session->ops = ops;
    session->spec = spec;
    session->result = TERMINAL_REGISTRATION_PENDING;
    session->completed = 0;

    if (ops->schedule_ui_task(ops->context, registration_ui_task, session) != 0) {
        session->result = TERMINAL_REGISTRATION_SCHEDULE_FAILED;
        session->completed = 1;
        return session->result;
    }

    return session->completed
        ? session->result
        : TERMINAL_REGISTRATION_PENDING;
}
