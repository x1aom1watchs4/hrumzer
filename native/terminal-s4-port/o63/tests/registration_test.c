#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "terminal_registration.h"

/* Do not use assert(): NDEBUG can silently compile every test away. */
#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "CHECK failed at %s:%d: %s\n", __FILE__, __LINE__, #condition); \
        return EXIT_FAILURE; \
    } \
} while (0)

typedef struct fake_state {
    int found, install_rc, launcher_rc, notification_rc, welcome_rc, reboot_rc;
    int schedule_rc, defer_task;
    int install_calls, launcher_calls, notification_calls, welcome_calls, reboot_calls;
    int schedule_calls, sequence;
    const char *welcome_message;
    terminal_ui_task_fn pending_task;
    void *pending_context;
} fake_state_t;

static int find_app(void *ctx, unsigned short id)
{
    fake_state_t *s = (fake_state_t *)ctx;
    if (id != 0xC2u) return -1;
    return s->found;
}
static int install_app(void *ctx, const terminal_app_spec_t *spec)
{
    fake_state_t *s = (fake_state_t *)ctx;
    if (spec->package_name[0] != 'c') return -1;
    s->install_calls++; s->sequence = s->sequence * 10 + 1;
    return s->install_rc;
}
static int refresh_launcher(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->launcher_calls++; s->sequence = s->sequence * 10 + 2;
    return s->launcher_rc;
}
static int notify_app(void *ctx, const terminal_app_spec_t *spec)
{
    fake_state_t *s = (fake_state_t *)ctx;
    (void)spec;
    s->notification_calls++; s->sequence = s->sequence * 10 + 3;
    return s->notification_rc;
}
static int arm_welcome(void *ctx, const char *message)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->welcome_calls++;
    s->welcome_message = message;
    s->sequence = s->sequence * 10 + 4;
    return s->welcome_rc;
}
static int reboot_watch(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->reboot_calls++; s->sequence = s->sequence * 10 + 5;
    return s->reboot_rc;
}
static int schedule_ui_task(void *ctx, terminal_ui_task_fn task, void *task_context)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->schedule_calls++;
    if (s->schedule_rc != 0) return s->schedule_rc;
    if (s->defer_task) {
        s->pending_task = task;
        s->pending_context = task_context;
    } else {
        task(task_context);
    }
    return 0;
}
static void reset_calls(fake_state_t *s)
{
    s->install_calls = s->launcher_calls = s->notification_calls = 0;
    s->welcome_calls = s->reboot_calls = s->schedule_calls = s->sequence = 0;
    s->welcome_message = 0;
    s->pending_task = 0;
    s->pending_context = 0;
}

int main(void)
{
    fake_state_t state = {0};
    terminal_app_spec_t spec = {
        0xC2u, 0u, "com.terminal.watchos", "TERMINAL", "/data/terminal.png"
    };
    terminal_platform_ops_t ops = {
        &state, schedule_ui_task, find_app, install_app,
        refresh_launcher, notify_app, arm_welcome, reboot_watch
    };
    terminal_registration_session_t session = {0};

    /* Synchronous fake dispatcher: verify required order inside UI task. */
    CHECK(terminal_register_app(&ops, &spec, &session) == TERMINAL_REGISTRATION_OK);
    CHECK(session.completed == 1 && session.result == TERMINAL_REGISTRATION_OK);
    CHECK(state.schedule_calls == 1 && state.sequence == 12345);
    CHECK(state.install_calls == 1 && state.launcher_calls == 1 &&
          state.notification_calls == 1 && state.welcome_calls == 1 &&
          state.reboot_calls == 1);
    CHECK(state.welcome_message != 0);
    CHECK(strcmp(state.welcome_message, TERMINAL_POST_BOOT_WELCOME_TEXT) == 0);

    /* Asynchronous dispatcher: caller receives PENDING until UI task runs. */
    reset_calls(&state); state.defer_task = 1;
    CHECK(terminal_register_app(&ops, &spec, &session) == TERMINAL_REGISTRATION_PENDING);
    CHECK(session.completed == 0 && state.install_calls == 0 && state.reboot_calls == 0);
    CHECK(state.pending_task != 0);
    state.pending_task(state.pending_context);
    CHECK(session.completed == 1 && session.result == TERMINAL_REGISTRATION_OK);
    CHECK(state.sequence == 12345 && state.reboot_calls == 1);

    /* Existing app is idempotent and does not arm a welcome or reboot. */
    reset_calls(&state); state.defer_task = 0; state.found = 1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_ALREADY_PRESENT);
    CHECK(state.install_calls == 0 && state.welcome_calls == 0 &&
          state.reboot_calls == 0);

    /* Lookup and install failures stop before later actions. */
    reset_calls(&state); state.found = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_LOOKUP_FAILED);
    CHECK(state.welcome_calls == 0 && state.reboot_calls == 0);
    reset_calls(&state); state.found = 0; state.install_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_INSTALL_FAILED);
    CHECK(state.install_calls == 1 && state.welcome_calls == 0 &&
          state.reboot_calls == 0);

    /* Partial post-install failures never trigger a reboot. */
    reset_calls(&state); state.install_rc = 0; state.launcher_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.welcome_calls == 0 && state.reboot_calls == 0);
    reset_calls(&state); state.launcher_rc = 0; state.notification_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.welcome_calls == 0 && state.reboot_calls == 0);
    reset_calls(&state); state.notification_rc = 0; state.welcome_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.welcome_calls == 1 && state.reboot_calls == 0);

    /* Reboot and dispatcher failures are distinct outcomes. */
    reset_calls(&state); state.welcome_rc = 0; state.reboot_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_REBOOT_FAILED);
    CHECK(state.sequence == 12345 && state.reboot_calls == 1);
    reset_calls(&state); state.reboot_rc = 0; state.schedule_rc = -1;
    CHECK(terminal_register_app(&ops, &spec, &session) ==
          TERMINAL_REGISTRATION_SCHEDULE_FAILED);
    CHECK(session.completed == 1 && state.install_calls == 0);

    /* Invalid specs and missing platform operations are rejected up front. */
    reset_calls(&state); state.schedule_rc = 0;
    terminal_app_spec_t invalid_spec = spec; invalid_spec.app_id = 0;
    CHECK(terminal_register_app(&ops, &invalid_spec, &session) ==
          TERMINAL_REGISTRATION_INVALID);
    terminal_platform_ops_t incomplete_ops = ops;
    incomplete_ops.reboot_watch = 0;
    CHECK(terminal_register_app(&incomplete_ops, &spec, &session) ==
          TERMINAL_REGISTRATION_INVALID);
    incomplete_ops = ops;
    incomplete_ops.arm_post_boot_welcome = 0;
    CHECK(terminal_register_app(&incomplete_ops, &spec, &session) ==
          TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(0, &spec, &session) == TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(&ops, 0, &session) == TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(&ops, &spec, 0) == TERMINAL_REGISTRATION_INVALID);

    puts("TERMINAL install-notify-arm-welcome-reboot host tests: PASS");
    return EXIT_SUCCESS;
}
