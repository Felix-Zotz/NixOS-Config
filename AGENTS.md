# AGENTS.md

Personal flake-based NixOS config for two `x86_64-linux` machines. Prefer small,
focused changes that match the existing structure.

## Hosts

| Flake output         | Directory                   | Role                           |
| -------------------- | --------------------------- | ------------------------------ |
| `Workstation-Server` | `hosts/workstation-server/` | Low-power headless server      |
| `Laptop-old`         | `hosts/laptop-old/`         | Old AMD laptop, LUKS-encrypted |

Shared modules live in `modules/nixos/`, Home Manager modules in `modules/home/`.

## Wiring

- Nothing is auto-imported. Add NixOS modules to each host's `default.nix` and
  Home Manager modules to `users/felix/default.nix`.
- Home Manager runs as a NixOS module. Do not add `homeConfigurations`.
- `hostName` is case-sensitive; Syncthing lowercases it to select device IDs.
- New flake inputs follow `nixpkgs`.
- The checkout on hosts is `/home/felix/.config/nixos`. Shell aliases and
  `nixd` hardcode it.

## Validation

No CI or tests. Track new files first, or
flake evaluation will not see them.

```bash
git add -N path/to/new.nix
nixfmt path/to/changed.nix
nix eval --raw .#nixosConfigurations.Workstation-Server.config.system.build.toplevel.drvPath
nix eval --raw .#nixosConfigurations.Laptop-old.config.system.build.toplevel.drvPath
```

Evaluate both hosts after changing anything shared. Use `nix build` on the
`toplevel` attribute when evaluation is not enough.

## Ask before

- Weakening the OpenCode sandbox (including blocked network ranges and
  `OPENCODE_DISABLE_PROJECT_CONFIG`), SSH hardening, or firewall rules.

## Never

- Print, copy, or commit secrets, or put them in the Nix store. They live on the
  host under `/etc/`.
- Bump `system.stateVersion` or `home.stateVersion`.
- Edit `flake.lock` by hand, or `hardware.nix` unless the hardware changed.
- Commit or push anything
- Touch unrelated uncommitted changes.

## When changing things

- Prefer Stylix targets over hardcoded colors.
- Markdown wraps near 80 columns.
