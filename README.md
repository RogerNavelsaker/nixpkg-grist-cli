# nixpkg-grist-cli

Nix flake for the Grist CLI (`grist`) and Grist Community Edition OCI image.

- `nix build .#default` / `.#grist-cli`: builds RogerNavelsaker/grist-cli v0.1.0 (rev `b4f8b2e8a8daad8e0ff8ca5df33979f69dfc56d0`, Rust, locked `Cargo.lock` via `cargoHash`) providing the `grist` binary. Downstream attr: `packages.x86_64-linux.grist-cli`.
- `nix run` / `nix run .#grist-cli -- --version`: runs `grist`.
- `nix build .#image`: builds the Community image derivation, tagged `ghcr.io/rogernavelsaker/grist:community`; exposes port 8484 and persists data at `/persist`.
- Supported system: `x86_64-linux`.


The legacy `gristctl` (grist-ctl v1.7.0) package was removed; `grist-cli` replaces it. `grist` is the REST API client (API-key and OAuth profiles, MCP bridge); it makes no claims about paid Creator features.
