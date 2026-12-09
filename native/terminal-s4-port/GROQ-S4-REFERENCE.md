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

## Public source availability

The public m0tral/MiWatchNativeApps repository currently exposes WatchS3/, mb10pro/, common/, and platform/ source trees. Its README documents the S3 and MB10 Pro native-module implementations. The Groq app implementation/source is not present in that repository tree.

Reference: https://github.com/m0tral/MiWatchNativeApps

Therefore Groq is presently a **behavioral/platform precedent**, not a source-code donor we can directly port. Do not copy binaries, firmware addresses, or undocumented structures from the classic S4 release into O63.

## How this changes TERMINAL's donor strategy

- **Classic S4 Groq:** strongest same-product-family precedent for a native app running on an S4 firmware. Use it to guide the questions we need to answer about app registration, networking/UI behavior, and supported firmware variants, but do not assume the 41 mm target has the same ABI.
- **Watch S3 native-app source:** best currently public source-level donor in m0tral's repository. Its registration, launcher, page lifecycle, notification, and LVGL-thread examples remain useful as patterns only.
- **Smart Band 10 Pro:** secondary reference for the alternate app/page ABI and build setup.

The implementation strategy is now split deliberately: use classic S4 Groq as evidence that the app concept exists on the S4 family, and use the published Watch S3 code as a readable implementation reference while independently validating every O63 binding.

## Target-specific unknowns

The TERMINAL target remains Xiaomi Watch S4 41 mm, M2502W1 / O63, Global, reported HyperOS 3.2.76. The classic S4 release versions above are not the target firmware. We still need an exact O63 firmware fingerprint and verified CPU/ELF ABI, module-loader behavior, LVGL/UI thread contract, app/page descriptors, launcher registration, and notification API.

Autostart remains out of scope until a reversible manual native-module test and app registration work on the target. No boot scripts or automatic reboot are introduced by this reference update.
