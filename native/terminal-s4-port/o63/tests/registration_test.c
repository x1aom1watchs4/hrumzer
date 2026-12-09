#include <stdio.h>
#include <stdlib.h>
#include <stddef.h>
#include "terminal_registration.h"

/* Do not use assert(): NDEBUG can silently compile every test away. */
#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "CHECK failed at %s:%d: %s\\n", __FILE__, __LINE__, #condition); \
        return EXIT_FAILURE; \
    } \
} while (0)

typedef struct fake_state {
    int found;
    int install_rc;
    int launcher_rc;
    int notification_rc;
    int install_calls;
    int launcher_calls;
    int notification_calls;
} fake_state_t;

static int find_app(void *ctx, uint16_t id)
{
    fake_state_t *s = (fake_state_t *)ctx;
    CHECK(id == 0xC2u);
    return s->found;
}

static int install_app(void *ctx, const terminal_app_spec_t *spec)
{
    fake_state_t *s = (fake_state_t *)ctx;
    CHECK(spec->package_name[0] == 'c');
    s->install_calls++;
    return s->install_rc;
}

static int refresh_launcher(void *ctx)
{
    fake_state_t *s = (fake_state_t *)ctx;
    s->launcher_calls++;
    return s->launcher_rc;
}

static int notify_app(void *ctx, const terminal_app_spec_t *spec)
{
    fake_state_t *s = (fake_state_t *)ctx;
    (void)spec;
    s->notification_calls++;
    return s->notification_rc;
}

static void reset_calls(fake_state_t *s)
{
    s->install_calls = 0;
    s->launcher_calls = 0;
    s->notification_calls = 0;
}

int main(void)
{
    fake_state_t state = {0};
    terminal_app_spec_t spec = {
        0xC2u, 0u, "com.terminal.watchos", "TERMINAL", "/data/terminal.png"
    };
    terminal_platform_ops_t ops = {
        &state, find_app, install_app, refresh_launcher, notify_app
    };

    /* Happy path: lookup -> install -> launcher -> notification. */
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_OK);
    CHECK(state.install_calls == 1 && state.launcher_calls == 1 &&
          state.notification_calls == 1);

    /* Idempotency: an existing app is not installed twice. */
    reset_calls(&state);
    state.found = 1;
    CHECK(terminal_register_app(&ops, &spec) ==
          TERMINAL_REGISTRATION_ALREADY_PRESENT);
    CHECK(state.install_calls == 0 && state.launcher_calls == 0 &&
          state.notification_calls == 0);

    /* Lookup errors stop before any mutation. */
    reset_calls(&state);
    state.found = -1;
    CHECK(terminal_register_app(&ops, &spec) ==
          TERMINAL_REGISTRATION_LOOKUP_FAILED);
    CHECK(state.install_calls == 0 && state.launcher_calls == 0 &&
          state.notification_calls == 0);

    /* Install errors stop before launcher refresh or notification. */
    reset_calls(&state);
    state.found = 0;
    state.install_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) ==
          TERMINAL_REGISTRATION_INSTALL_FAILED);
    CHECK(state.install_calls == 1 && state.launcher_calls == 0 &&
          state.notification_calls == 0);

    /* A launcher failure is reported as partial success; no notification. */
    reset_calls(&state);
    state.install_rc = 0;
    state.launcher_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.install_calls == 1 && state.launcher_calls == 1 &&
          state.notification_calls == 0);

    /* A notification failure is also partial success after install/refresh. */
    reset_calls(&state);
    state.launcher_rc = 0;
    state.notification_rc = -1;
    CHECK(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_PARTIAL);
    CHECK(state.install_calls == 1 && state.launcher_calls == 1 &&
          state.notification_calls == 1);

    /* Invalid specs and missing platform callbacks are rejected up front. */
    reset_calls(&state);
    terminal_app_spec_t invalid_spec = spec;
    invalid_spec.app_id = 0;
    CHECK(terminal_register_app(&ops, &invalid_spec) ==
          TERMINAL_REGISTRATION_INVALID);
    CHECK(state.install_calls == 0 && state.launcher_calls == 0 &&
          state.notification_calls == 0);

    terminal_platform_ops_t incomplete_ops = ops;
    incomplete_ops.refresh_launcher = NULL;
    CHECK(terminal_register_app(&incomplete_ops, &spec) ==
          TERMINAL_REGISTRATION_INVALID);
    CHECK(state.install_calls == 0 && state.launcher_calls == 0 &&
          state.notification_calls == 0);

    CHECK(terminal_register_app(NULL, &spec) == TERMINAL_REGISTRATION_INVALID);
    CHECK(terminal_register_app(&ops, NULL) == TERMINAL_REGISTRATION_INVALID);

    puts("TERMINAL registration host tests: PASS");
    return EXIT_SUCCESS;
}
