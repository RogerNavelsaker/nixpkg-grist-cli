# nixpkg-grist-cli

Nix flake for the upstream Grist CLI and Grist Community Edition OCI image.

- `nix build .#default`: builds upstream Ville-Eurometropole-Strasbourg/grist-ctl v1.7.0 as `gristctl`.
- `nix run`: runs `gristctl`.
- `nix build .#image`: builds the Community image derivation, tagged `ghcr.io/rogernavelsaker/grist:community`; exposes port 8484 and persists data at `/persist`.
- Supported system: `x86_64-linux`.

The CLI is an upstream API client; this package makes no claims about paid Creator features or MCP support.
