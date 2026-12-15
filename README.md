# nixpkg-grist-cli

Nix flake for the upstream Grist CLI and Grist Community Edition OCI image.

- `nix build .#default`: builds upstream Ville-Eurometropole-Strasbourg/grist-ctl v1.7.0 as `gristctl`.
- `nix run`: runs `gristctl`.
- `nix build .#grist-cli`: builds RogerNavelsaker/grist-cli v0.1.0 (rev `b4f8b2e8a8daad8e0ff8ca5df33979f69dfc56d0`, Rust, locked `Cargo.lock` via `cargoHash`) providing the `grist` binary. Downstream attr: `packages.x86_64-linux.grist-cli`; `nix run .#grist-cli -- --version`. Distinct from legacy `gristctl` (still `default`).
- `nix build .#image`: builds the Community image derivation, tagged `ghcr.io/rogernavelsaker/grist:community`; exposes port 8484 and persists data at `/persist`.
- Supported system: `x86_64-linux`.

The CLI is an upstream API client; this package makes no claims about paid Creator features or MCP support.
