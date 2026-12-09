# S4 41 mm Lua face build-route audit

Date: 2026-12-09

## New public reference inspected

The public project [hassan-xsf/band-face-pack](https://github.com/hassan-xsf/band-face-pack) provides a reproducible Windows build route for Lua watchfaces using EasyFace. Its README lists a generic Xiaomi Watch S4 466×466 round-screen port, but explicitly labels it **Beta** because it has not been tried on that watch. The same README says the build uses Windows, EasyFace Compiler, and the project's `build_face.ps1` script.

Relevant source:
- Build guide and device support table: https://github.com/hassan-xsf/band-face-pack#which-watches and https://github.com/hassan-xsf/band-face-pack#build-from-source
- Device port implementation: https://github.com/hassan-xsf/band-face-pack/blob/main/port/port.py
- Example project metadata: https://github.com/hassan-xsf/band-face-pack/blob/main/src/wf_lua_stride/module.fprj
- Build script: https://github.com/hassan-xsf/band-face-pack/blob/main/build_face.ps1

## Important DeviceType finding

The upstream `port/port.py` hardcodes the generic `watchs4` target as:

- DeviceType: `462`
- Display: 466×466
- Round-screen radius: 233 px

Its project metadata also shows `DeviceType="567"` for the Band 10 Pro source project before porting; the port script rewrites that value to the selected target.

This establishes that **462 is the generic S4 profile used by this community project's port script**. It does *not* establish that 462 is valid for Xiaomi Watch S4 41 mm / O63 / M2502W1. The repository's support table says only “Xiaomi Watch S4”, calls it beta, and does not distinguish 41 mm from 47 mm. The target watch's screen resolution matching 466×466 is not sufficient proof of matching firmware face DeviceType.

Therefore:
- Do not copy DeviceType 462 into the S4 41 mm project.
- Do not use the generic `watchs4.face` package as a confirmed 41 mm package.
- Keep the existing F1 geometry result as evidence only that the calibration face was accepted/displayed; it does not validate the generic EasyFace DeviceType.
- Keep the target profile's `device_type: null` until O63-specific evidence is found.

## Compiler release check

EasyFace v4.51 release metadata confirms the archive `EasyFace_Gen2_CompilerV451.zip` exists. Its release notes do not mention O63 or S4 41 mm support. Release asset SHA-256 published by GitHub:

`70d4ee7a6f3595ac6c9a436b55798e5aa229c50542c89d49689a87a74a534d1e`

Release: https://github.com/m0tral/EasyFace/releases/tag/v4.51

The compiler archive is a toolchain, not a model compatibility database. Its existence alone does not resolve the missing O63 face type.

## Build decision

The generic S4 route is useful as a source/build reference, but not safe to promote into the target's installable artifact. The TERMINAL Lua source remains syntax-checked only. The previous F6 artifact is a calibration prototype, not a package containing the latest TERMINAL UI.

Next acceptable evidence:
1. An O63/M2502W1-specific EasyFace profile or DeviceInfo entry from a trustworthy source; or
2. A known-good S4 41 mm Global `.face` project whose device metadata can be inspected without modifying firmware; or
3. A documented, reversible test path that independently confirms the target DeviceType.

No firmware changes, guessed DeviceType, or automatic reboot behavior are introduced by this audit.
