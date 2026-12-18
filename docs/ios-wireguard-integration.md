# iOS WireGuard integration plan

This document records the verified integration path for a real WireGuard tunnel in EzzGameBoost iOS. It intentionally does not add a placeholder packet-tunnel provider that reports a successful connection without forwarding traffic.

## Verified upstream requirements

The official WireGuard Apple project provides `WireGuardKit`, `WireGuardAdapter`, and a reference `PacketTunnelProvider`.

- Upstream repository: https://github.com/WireGuard/wireguard-apple
- Swift package URL: https://git.zx2c4.com/wireguard-apple
- The packet-tunnel extension must subclass `NEPacketTunnelProvider`.
- The extension point is `com.apple.networkextension.packet-tunnel`.
- `WireGuardKit` links to `wireguard-go-bridge`; Swift Package Manager does not build that Go bridge automatically.
- The upstream build instructions require a separate External Build System target that runs `make` in `Sources/WireGuardKitGo`, with the iOS SDK, and a dependency from the packet-tunnel extension target.
- Both the containing app and packet-tunnel extension need the matching Network Extension capability/entitlement and provisioning support.

## Implementation sequence

1. Pin a reviewed WireGuard Apple release/commit instead of depending on a moving branch.
2. Add an XcodeGen app-extension target with:
   - bundle identifier `com.ezzdigi.ezzgameboost.ios.PacketTunnel`
   - extension point `com.apple.networkextension.packet-tunnel`
   - `NSExtensionPrincipalClass` set to the provider class
   - iOS Network Extension entitlement configured for packet tunneling
3. Add a reproducible Go bridge build for the iOS SDK in GitHub Actions. Build for device and simulator architectures as separate outputs; do not mix simulator and device binaries.
4. Link `WireGuardKit` and the matching bridge library into both the host app where required and the packet-tunnel extension, following the upstream instructions.
5. Implement the provider using the upstream `WireGuardAdapter` lifecycle:
   - validate and parse the selected configuration
   - apply tunnel network settings
   - start the WireGuard backend
   - stop it cleanly and report errors accurately
6. Implement host-side `NETunnelProviderManager` profile management, configuration updates, start/stop, and status observation.
7. Add tests for malformed configs, missing keys, invalid endpoints, and start/stop error paths.
8. Build on GitHub Actions. Device installation and live tunnel verification remain blocked until the Apple Developer team has the Network Extension capability and a matching provisioning profile.

## Acceptance criteria

- The app must never display “Connected” until the system reports the tunnel as connected.
- A failed start must show a useful error and must not trigger an aggressive reconnect loop.
- Private keys and full tunnel configurations must not be written to logs or committed to the repository.
- The iOS simulator build is only a compile check; it does not prove that a VPN tunnel works on a physical iPhone.
- AmneziaWG and Xray/V2Ray are separate engine integrations and must not be presented as supported by the WireGuard engine.

## Current state

The app currently builds successfully for the iOS Simulator. The app-extension target, WireGuardKit/Go bridge, Apple entitlement, device signing, and live-device tests are not yet integrated.
