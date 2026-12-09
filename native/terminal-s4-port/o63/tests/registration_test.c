#include <assert.h>
#include "terminal_registration.h"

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
    assert(id == 0xC2u);
    return s->found;
}
static int install_app(void *ctx, const terminal_app_spec_t *spec)
{
    fake_state_t *s = (fake_state_t *)ctx;
    assert(spec->package_name[0] == 'c');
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

int main(void)
{
    fake_state_t state = {0};
    terminal_app_spec_t spec = {
        0xC2u, 0u, "com.terminal.watchos", "TERMINAL", "/data/terminal.png"
    };
    terminal_platform_ops_t ops = {
        &state, find_app, install_app, refresh_launcher, notify_app
    };

    assert(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_OK);
    assert(state.install_calls == 1 && state.launcher_calls == 1 &&
           state.notification_calls == 1);

    state.found = 1;
    assert(terminal_register_app(&ops, &spec) ==
           TERMINAL_REGISTRATION_ALREADY_PRESENT);
    assert(state.install_calls == 1);

    state.found = 0;
    state.launcher_rc = -1;
    assert(terminal_register_app(&ops, &spec) == TERMINAL_REGISTRATION_PARTIAL);
    assert(state.install_calls == 2 && state.launcher_calls == 2 &&
           state.notification_calls == 1);

    return 0;
}
