#include "terminal_boot_welcome.h"

static void boot_welcome_ui_task(void *task_context)
{
    terminal_boot_welcome_session_t *session =
        (terminal_boot_welcome_session_t *)task_context;
    const terminal_boot_welcome_ops_t *ops = session->ops;
    int pending = ops->welcome_is_pending(ops->context);

    if (pending < 0) {
        session->result = TERMINAL_BOOT_WELCOME_STORAGE_FAILED;
    } else if (pending == 0) {
        session->result = TERMINAL_BOOT_WELCOME_NOT_PENDING;
    } else if (ops->show_fullscreen_welcome(
                   ops->context, TERMINAL_POST_BOOT_WELCOME_TEXT) != 0) {
        /* Leave the marker armed so a later startup can retry. */
        session->result = TERMINAL_BOOT_WELCOME_DISPLAY_FAILED;
    } else if (ops->clear_welcome_pending(ops->context) != 0) {
        session->result = TERMINAL_BOOT_WELCOME_STORAGE_FAILED;
    } else {
        session->result = TERMINAL_BOOT_WELCOME_SHOWN;
    }

    session->completed = 1;
}

int terminal_handle_boot_welcome(const terminal_boot_welcome_ops_t *ops,
                                 terminal_boot_welcome_session_t *session)
{
    if (ops == 0 || session == 0 || ops->schedule_ui_task == 0 ||
        ops->welcome_is_pending == 0 ||
        ops->show_fullscreen_welcome == 0 ||
        ops->clear_welcome_pending == 0) {
        return TERMINAL_BOOT_WELCOME_INVALID;
    }

    session->ops = ops;
    session->result = TERMINAL_BOOT_WELCOME_PENDING;
    session->completed = 0;

    if (ops->schedule_ui_task(ops->context, boot_welcome_ui_task, session) != 0) {
        session->result = TERMINAL_BOOT_WELCOME_SCHEDULE_FAILED;
        session->completed = 1;
        return session->result;
    }

    return session->completed
        ? session->result
        : TERMINAL_BOOT_WELCOME_PENDING;
}
