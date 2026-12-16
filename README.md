# nixpkg-grist-cli

Nix flake for the Rust Grist CLI (`grist`), the upstream Go `gristctl`, and the Grist Community Edition OCI image. Supported system: `x86_64-linux`.

| Output | What |
| --- | --- |
| `packages.default`, `packages.grist-cli`, `apps.default`, `apps.grist-cli` | [RogerNavelsaker/grist-cli](https://github.com/RogerNavelsaker/grist-cli) (Rust, binary `grist`), pinned rev + hash in `flake.nix`, built with `cargoLock.lockFile` from upstream `Cargo.lock` |
| `packages.gristctl`, `apps.gristctl` | upstream Go `gristctl` v1.7.0 (grist-ctl). Kept during migration; was `default` before |
| `packages.image` | Community OCI image `ghcr.io/rogernavelsaker/grist:community` (unchanged; built and published by `image.yml`) |

```sh
nix run . -- --version          # grist
nix run .#gristctl -- --help    # legacy gristctl
nix build .#image               # Community image
```

Migration: `default` changed from `gristctl` to `grist-cli`. Use `.#gristctl` for the old binary.

Keyring: `grist-cli` depends on `keyring` v4 (OS secret store). The build needs no system libraries; at runtime a Secret Service provider (e.g. gnome-keyring/KeePassXC) is only needed for commands that store credentials in the keyring.

## Updating the pin

`./update.sh` moves the pin to upstream `main` head, refreshing `rev`, `hash`, and `version` in `flake.nix` and printing a summary (`--dry-run` only reports). Sync metadata: `.nixpkg-sync.json` (`git-head`).

## Dev shell

`devenv shell` (or direnv via `.envrc`); tooling comes from the shared devenv config.
