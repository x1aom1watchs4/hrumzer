# O63 read-only capability probe

This directory contains a deliberately limited Lua probe for the Xiaomi Watch S4 41 mm (O63 / M2502W1).

## What it checks

`o63_lua_module_probe.lua` calls `pcall(require, name)` for the host modules documented for S4 41 mm:

- `activity`
- `dataman`
- `topic`
- `animengine`
- `navigator`
- `vibrator`
- `screen` (included as a negative/control check; the Vela guide says it returns an empty table)

It returns a Lua array containing each module name, whether `require` succeeded, the returned value's type, and any error string.

## Safety boundary

The probe does **not** call functions exported by these modules. It does not execute shell commands, access files, modify settings, install/register apps, change boot configuration, or reboot the watch. It is intended to answer only the first question: which documented Lua modules can be loaded on the actual O63 firmware?

## Current evidence

The community Vela Lua guide's compatibility table marks `activity`, `dataman`, `topic`, `animengine`, `navigator`, `vibrator`, and `screen` as present on Xiaomi Watch S4 41 mm. The same guide notes that `screen` returns an empty table and that stable business functions were not confirmed for `miwear`.

Source: https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/

This is a published compatibility claim, not yet a result measured on this user's watch/firmware. The user's Mi Fitness value `3.2.76` is a device-version label, not a verified firmware build fingerprint.

## Why this is a separate probe

The working TERMINAL face is intentionally unchanged. This probe is not wired into the production face or the Quick App. Once a safe diagnostic display path is selected, the returned array can be shown without changing system state.

## What this does not prove

Successful `require` calls do not prove that O63 exposes a NuttX shell bridge, native ELF loading, Xiaomi Package Manager registration, persistent app registration, notifications, or a reboot API. Those remain separate compatibility questions.
