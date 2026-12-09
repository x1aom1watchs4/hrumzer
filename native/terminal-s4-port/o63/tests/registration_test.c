#include <stdio.h>
#include <stdlib.h>
#include "terminal_registration.h"

/* Do not use assert(): NDEBUG can silently compile every test away. */
#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "CHECK failed at %s:%d: %s\n", __FILE__, __LINE__, #condition); \
        return EXIT_FAILURE; \
    } \
} while (0)

typedef struct fake_state {
    int found, install_rc, launcher_rc, notification_rc, reboot_rc;
    int install_calls, launcher_calls, notification_calls, reboot_calls;
    int sequence;
} fake_state_t;

static int find_app(void *ctx, uint16_t id)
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
static int reboot_watch(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->reboot_calls++; s->sequence = s->sequence * 10 + 4;
    return s->reboot_rc;
}
static void reset_calls(fake_state_t *s)
{
    s->install_calls = s->launcher_calls = s->notification_calls = 0;
    s->reboot_calls = s->sequence = 0;
}

int main(void)
{
    fake_state_t state = {0};
    terminal_app_spec_t spec = {
        0xC2u, 0u, "com.terminal.watchos", "TERMINAL", "/data/terminal.png"
    };
    terminal_platform_ops_t ops = {
        &state, find_app, install_app, refresh_launcher, notify_app, reboot_watch
    };

    /* Happy path proves the required order, including reboot last. */
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_OK);
    CHECK(state.install_calls == 1 && state.launcher_calls == 1 &&
          state.notification_calls == 1 && state.reboot_calls == 1);
    CHECK(state.sequence == 1234);

    /* Idempotency: an existing app is not installed or rebooted again. */
    reset_calls(&state); state.found = 1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_ALREADY_PRESENT);
    CHECK(state.install_calls == 0 && state.launcher_calls == 0 &&
          state.notification_calls == 0 && state.reboot_calls == 0);

    /* Lookup and install failures stop before later actions. */
    reset_calls(&state); state.found = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_LOOKUP_FAILED);
    CHECK(state.reboot_calls == 0);
    reset_calls(&state); state.found = 0; state.install_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_INSTALL_FAILED);
    CHECK(state.install_calls == 1 && state.reboot_calls == 0);

    /* Partial post-install failures never trigger a reboot. */
    reset_calls(&state); state.install_rc = 0; state.launcher_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.reboot_calls == 0);
    reset_calls(&state); state.launcher_rc = 0; state.notification_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.notification_calls == 1 && state.reboot_calls == 0);

    /* Reboot failure is distinct: app registration already succeeded. */
    reset_calls(&state); state.notification_rc = 0; state.reboot_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_REBOOT_FAILED);
    CHECK(state.sequence == 1234 && state.reboot_calls == 1);

    /* Invalid specs and missing platform operations are rejected up front. */
    reset_calls(&state); state.reboot_rc = 0;
    terminal_app_spec_t invalid_spec = spec; invalid_spec.app_id = 0;
    CHECK(terminal_register_app(&ops, &invalid_spec) == TERMINAL_REGISTRATION_INVALID);
    terminal_platform_ops_t incomplete_ops = ops; incomplete_ops.reboot_watch = NULL;
    CHECK(terminal_register_app(&incomplete_ops, &spec) == TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(NULL, &spec) == TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(&ops, NULL) == TERMINAL_REGISTRATION_INVALID);

    puts("TERMINAL install-notify-reboot host tests: PASS");
    return EXIT_SUCCESS;
}
