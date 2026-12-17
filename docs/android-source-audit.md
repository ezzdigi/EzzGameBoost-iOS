# Android source audit for the iOS port

Source archive reviewed: `EzzBoostGame-main (14) (15).zip`.

This document records capabilities found in the supplied Android source. It is an implementation checklist, not a claim that the iOS app already supports them.

## Confirmed Android modules

| Area | Source files | Observed capabilities |
|---|---|---|
| Main app and navigation | `MainActivity.kt`, `Features.kt`, `Views.kt`, `Tr.kt` | Main shell, tabs, theme/palette helpers, Persian/English text |
| Device and network stats | `ToolsStats.kt`, `Services.kt`, `NetworkDns.kt` | Device/network information, ping targets, custom targets and history |
| DNS gaming | `DnsGaming.kt`, `DnsWg.kt`, `NetworkDns.kt` | Custom DNS entry/testing, DNS provider selection, local DNS VPN and WireGuard-backed DNS |
| DNS benchmarking | `NetworkDns.kt`, `SpeedTest.kt` | DNS probing, best-DNS selection, ping/loss and throughput tests |
| Gaming library | `HomeGames.kt`, `Profiles.kt`, `OtherGames.kt` | Installed-app/game list, favorites, per-game profiles and launch flow |
| WireGuard | `MainActivity.kt`, `Awg.kt` | Standard WireGuard tunnel handling and config parsing |
| AmneziaWG | `Awg.kt` | Separate backend selection for configs containing Amnezia obfuscation fields |
| V2Ray/Xray | `V2Service.kt`, `V2Config.kt`, `V2Configs.kt` | Xray core adapter and V2 configuration parsing; Android build expects an optional AAR |
| Premium account | `Subscription.kt` | Login/logout, subscription status, expiry, server synchronization and account UI |
| Config creation | `ConfigMaker.kt` | Subscription config generation flow |
| Server measurements | `SpeedTest.kt` | Packet-loss, ping, download and upload measurements |
| Persistent tunnel support | `WgKeepService.kt`, `VpnMisc.kt` | Android tunnel lifecycle and keep-alive support |

## iOS implementation plan

1. Rebuild the app shell and feature navigation in SwiftUI.
2. Port data models, favorites, profiles, server lists, ping history and subscription state.
3. Implement API adapters only after documenting the real request/response formats used by the Android source and panel.
4. Implement VPN support using Apple's Network Extension architecture and obtain the required entitlements.
5. Integrate and validate iOS-compatible tunnel engines separately: WireGuard first, then investigate AmneziaWG and Xray/V2Ray.
6. Replace Android-only device features with honest iOS equivalents or mark them unavailable.
7. Test on a physical iPhone, including network changes, backgrounding, reconnect behavior, battery and thermal impact.

## Important platform differences

- iOS does not provide Android-style unrestricted per-installed-game VPN routing. Any app-specific routing must be designed around the capabilities and entitlements Apple permits.
- Android RAM boosting, installed-app enumeration, home-screen widgets, Quick Settings tiles, foreground services and notification controls do not have direct one-to-one iOS equivalents.
- Network Extension VPN functionality requires the appropriate Apple capability/entitlement and provisioning. A simulator build does not prove that a VPN can run on a real iPhone.
- The supplied Android source references WireGuard and AmneziaWG Android libraries, and an optional Xray AAR. These binaries cannot simply be reused in an iOS app.
- Server configuration JSON may contain private keys or credentials. Do not copy live secrets into this public repository; use sanitized examples and retrieve user-specific configuration securely at runtime.

## Completion rule

A feature is complete only after its iOS implementation builds and the behavior is verified on a physical iPhone. A SwiftUI screen or simulator-only build is not evidence that VPN connectivity works.
