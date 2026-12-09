# Groq native app on classic Xiaomi Watch S4 — porting reference

## Verified public report

m0tral's public Mi Watch news channel announces a native app named **Groq** (not Grok), described as a voice AI chat using Groq infrastructure and OpenAI/GPT-OSS-120B. The post lists these supported firmware builds:

| Device | Region | Firmware |
|---|---|---|
| Xiaomi Watch S4 (classic) | China | 3.201.79 |
| Xiaomi Watch S4 (classic) | Global | 5.4.2 |
| Xiaomi Watch S3 | China | 4.8.0 |
| Xiaomi Watch S3 | Global | 2.6.0 |
| Redmi Watch 5 | China | 3.100.138 / 3.100.139 |
| Redmi Watch 5 | Global | 3.102.138 / 3.102.139 |

Source: https://t.me/s/mi_watch_news (m0tral community/news channel; post headed “Native app: Groq”).

This is evidence that m0tral has delivered a native application for the **classic S4** firmware builds above. It is not evidence that the S4 41 mm M2502W1 / O63 shares the same CPU, ELF ABI, Package Manager structures, memory map, or firmware APIs.

## Public source availability audit

- The public `m0tral/MiWatchNativeApps` repository exposes `WatchS3/`, `mb10pro/`, `common/`, and `platform/` source trees. Its README documents native-module examples for Watch S3 and Smart Band 10 Pro. The Groq implementation is not present in this repository tree.
- `m0tral/MiWatchHyperOSApps` describes Vela/HyperOS app samples for S1 Pro, MB8 Pro, RW4, S3, MB9 and MB9 Pro. Its public top-level device folders are `mb8pro/` and `rw4/`; it does not currently expose a classic S4 Groq implementation.
- `m0tral/WatchSDK` describes a Mi Band 8 Pro phone-to-band communication SDK. It is not a native S4 app ABI reference.
- A public GitHub code search for `Groq` under the m0tral account returned no indexed code results at the time of this audit. This does not rule out release packages or source shared outside GitHub.

References:
- https://github.com/m0tral/MiWatchNativeApps
- https://github.com/m0tral/MiWatchHyperOSApps
- https://github.com/m0tral/WatchSDK
- https://github.com/search?q=Groq+user%3Am0tral&type=code

Therefore Groq is presently a **behavioral/platform precedent**, not a source-code donor we can directly port from the public repositories inspected. Do not copy binaries, firmware addresses, or undocumented structures from the classic S4 release into O63.

## How this changes TERMINAL's donor strategy

- **Classic S4 Groq:** strongest same-product-family precedent for a native app running on an S4 firmware. Use it to guide the questions we need to answer about app registration, networking/UI behavior, and supported firmware variants, but do not assume the 41 mm target has the same ABI.
- **Watch S3 native-app source:** best currently public source-level donor in m0tral's repositories. Its registration, launcher, page lifecycle, notification, and LVGL-thread examples remain useful as patterns only.
- **Smart Band 10 Pro:** secondary reference for the alternate app/page ABI and build setup.
- **Vela/HyperOS JS samples and WatchSDK:** separate app/communication technologies; they are not interchangeable with the NuttX native-module ABI.

The implementation strategy is split deliberately: use classic S4 Groq as evidence that the app concept exists on the S4 family, and use the published Watch S3 code as a readable native-module implementation reference while independently validating every O63 binding.

## Target-specific unknowns

The TERMINAL target remains Xiaomi Watch S4 41 mm, M2502W1 / O63, Global, reported HyperOS 3.2.76. The classic S4 release versions above are not the target firmware. We still need an exact O63 firmware fingerprint and verified CPU/ELF ABI, module-loader behavior, LVGL/UI thread contract, app/page descriptors, launcher registration, and notification API.

Autostart remains out of scope until a reversible manual native-module test and app registration work on the target. No boot scripts or automatic reboot are introduced by this reference update.
