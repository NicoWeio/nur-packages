# Captive Portal Auto Login

Run a one-shot captive portal check:

```sh
nix run github:NicoWeio/nur-packages#captivePortalAutoLogin -- --oneshot
```

Omit `--oneshot` for continuous monitoring. NetworkManager connectivity
checking must be enabled. Nix supplies the Java runtime and `nmcli` via the
package wrapper; no global Java installation is required.

This package uses the upstream release's hash-pinned `linux-shadow.jar`,
not a Gradle source build. Upstream currently has no explicit license, so
it is marked unfree rather than unfreeRedistributable. Do not redistribute
the build output through a public binary cache without permission.
