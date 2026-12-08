# Wrist Web — Xiaomi Watch S4 41 mm

A text-first web browser for the round 466 × 466 Xiaomi Watch S4 41 mm, built as a Xiaomi Vela JS application.

## Features

- Search queries with Google Search.
- Open an HTTPS/HTTP website by entering its address.
- Convert HTML pages to readable plain text (no embedded web engine or JavaScript execution).
- Extract a small set of page links; tap a link to open it.
- On-screen QWERTY keyboard for entering queries and URLs.
- Back/forward navigation.
- Small response and display limits to keep watch memory use predictable.
- Device information label: **Bluetooth 5.4 (watch specification)**.

## Connectivity note

Xiaomi lists Bluetooth 5.4 for the Watch S4 41 mm. The Vela documentation lists `@system.fetch` as supported on Xiaomi Watch S4, so this app uses that system network API for web requests.

The app does **not** create a separate BLE connection. The Vela Bluetooth BLE API is listed as unsupported on Xiaomi Watch S4. The Bluetooth 5.4 label describes the watch hardware specification; it is not a live negotiated-link measurement. Internet access still depends on the watch/phone/firmware network path being available.

This is a **text browser**, not a full graphical browser: pages requiring JavaScript, complex login flows, cookies, images, video, or interactive web apps may not render or work.

## Build with AIoT-toolkit 2.x

Requirements: Node.js 16 or newer and npm.

```sh
npm install
npm run build
```

The build script runs `aiot build` and creates a debug RPK under `dist/`. The GitHub Actions workflow also attempts this build on pushes to `main` and uploads the RPK as an artifact when the build succeeds.

To run the development server/emulator:

```sh
npm start
```

## Release signing

No signing keys are included in this repository. For a release build, use your own Vela signing files at:

- `sign/private.pem`
- `sign/certificate.pem`

Then run:

```sh
npm run release
```

**Never commit `private.pem` or any private signing key.** The `sign/` directory and generated build output are ignored by Git.

## Install on a test device

Follow Xiaomi's current Vela developer/debug installation process for your firmware and Mi Fitness app. Access to third-party app installation/debug menus may be limited to developer or test configurations. A successful package build alone does not prove installation/runtime compatibility on every firmware revision.

## Project layout

- `src/manifest.json` — Vela app metadata, routing, screen design width and system.fetch declaration.
- `src/pages/index/index.ux` — text browser UI, on-screen keyboard, fetch/search, text extraction and navigation.
- `src/app.ux` — application lifecycle hooks.

## References

- Xiaomi Watch S4 41 mm specifications: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
- Vela data fetch API: https://iot.mi.com/vela/quickapp/en/features/network/fetch.html
- Vela Bluetooth BLE support matrix: https://iot.mi.com/vela/quickapp/en/features/system/bluetooth.html
- AIoT-toolkit commands: https://iot.mi.com/vela/quickapp/en/tools/toolkit/start.html
- Vela packaging and signing: https://iot.mi.com/vela/quickapp/en/tools/release/start.html
