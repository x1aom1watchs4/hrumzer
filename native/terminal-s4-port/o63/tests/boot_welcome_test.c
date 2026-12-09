#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "terminal_boot_welcome.h"

#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "CHECK failed at %s:%d: %s\n", __FILE__, __LINE__, #condition); \
        return EXIT_FAILURE; \
    } \
} while (0)

typedef struct fake_state {
    int pending, pending_error, show_rc, clear_rc, schedule_rc, defer_task;
    int show_calls, clear_calls, schedule_calls;
    const char *shown_message;
    terminal_ui_task_fn task;
    void *task_context;
} fake_state_t;

static int schedule(void *ctx, terminal_ui_task_fn task, void *task_context)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->schedule_calls++;
    if (s->schedule_rc) return s->schedule_rc;
    if (s->defer_task) {
        s->task = task;
        s->task_context = task_context;
    } else {
        task(task_context);
    }
    return 0;
}
static int is_pending(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    return s->pending_error ? -1 : s->pending;
}
static int show(void *ctx, const char *message)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->show_calls++;
    s->shown_message = message;
    return s->show_rc;
}
static int clear_pending(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->clear_calls++;
    if (s->clear_rc) return s->clear_rc;
    s->pending = 0;
    return 0;
}

int main(void)
{
    fake_state_t state = {0};
    terminal_boot_welcome_ops_t ops = {
        &state, schedule, is_pending, show, clear_pending
    };
    terminal_boot_welcome_session_t session = {0};

    state.pending = 1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_SHOWN);
    CHECK(session.completed && state.show_calls == 1 && state.clear_calls == 1);
    CHECK(state.pending == 0);
    CHECK(strcmp(state.shown_message, TERMINAL_POST_BOOT_WELCOME_TEXT) == 0);

    /* A second boot does not repeat the one-shot greeting. */
    state.show_calls = state.clear_calls = 0;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_NOT_PENDING);
    CHECK(state.show_calls == 0 && state.clear_calls == 0);

    /* If display fails, retain the marker so a later boot can retry. */
    state.pending = 1; state.show_rc = -1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_DISPLAY_FAILED);
    CHECK(state.pending == 1 && state.clear_calls == 0);

    /* If marker clearing fails, report storage failure. */
    state.show_rc = 0; state.clear_rc = -1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_STORAGE_FAILED);
    CHECK(state.pending == 1);

    /* Deferred UI dispatch is supported. */
    state.clear_rc = 0; state.pending = 1; state.defer_task = 1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_PENDING);
    CHECK(!session.completed && state.task != 0);
    state.task(state.task_context);
    CHECK(session.completed && session.result == TERMINAL_BOOT_WELCOME_SHOWN);

    /* Storage, scheduling, and argument errors are distinct. */
    state.defer_task = 0; state.pending_error = 1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_STORAGE_FAILED);
    state.pending_error = 0; state.schedule_rc = -1;
    CHECK(terminal_handle_boot_welcome(&ops, &session) ==
          TERMINAL_BOOT_WELCOME_SCHEDULE_FAILED);
    CHECK(terminal_handle_boot_welcome(0, &session) ==
          TERMINAL_BOOT_WELCOME_INVALID);
    CHECK(terminal_handle_boot_welcome(&ops, 0) ==
          TERMINAL_BOOT_WELCOME_INVALID);

    puts("TERMINAL one-shot full-screen boot welcome host tests: PASS");
    return EXIT_SUCCESS;
}
