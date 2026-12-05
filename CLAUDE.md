# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

There is no test suite. Validation is done by building the flake.

- Enter the dev shell (provides the rebuild helpers below): `nix develop` (also loaded automatically via direnv, `.envrc`).
- `nrbb`: build the host configuration (`nixos-rebuild build --flake .#B550I-AORUS-PRO-AX-rev-12`). Use this to check a change compiles.
- `nrbt`: `nixos-rebuild test` on the host (activates without adding a boot entry). Runs under sudo.
- `nrbsp <profile>`: `nixos-rebuild switch -p <profile>` on the host. Runs under sudo.
- Format: `nix fmt` (treefmt with nixfmt). The git pre-commit hook also runs nixfmt.
- Build a custom neovim: `nix run .#neovim-build -- --lsp.ts_ls=true --ai.claude=true` (flags: `lsp.ts_ls`, `lsp.jdk8`, `lsp.jdk17`, `ai.claude`, `ai.copilot`; run from the repo root). Output lands in the `nixbuild-neovim` symlink.
- Secrets: edit with `sops secrets/<file>.yaml`. Keys are defined in `.sops.yaml`.

## Architecture

This is a flake-parts based NixOS + Home Manager configuration. Everything is a flake-parts module that registers itself under a named output, and the host and user configurations pull those modules together by name.

- `flake.nix` imports every module explicitly (`flake-parts.flakeModules.modules`, home-manager, treefmt, git-hooks). New top-level modules must be added to its `imports` list, and `packages/default.nix` must be updated for new packages.
- Module outputs follow a convention: `flake.nixosModules.<name>` for system-level config, `flake.homeModules.<name>` for Home Manager config, and `flake.homeModules.user-<name>` for a user's full home config (`users/developer.nix`).
- Each host is a flake-parts module at `hosts/<name>.nix` that defines `nixosConfigurations.<name>`. Its plain NixOS modules live in `hosts/<name>/`, grouped by option namespace (e.g. all `services.*` in `services.nix`). The real host is `B550I-AORUS-PRO-AX-rev-12`, which also pulls in `self.nixosModules.*` and `self.homeModules.user-developer` (home-manager with `useGlobalPkgs`). `hosts/test.nix` is a VM variant used for testing.
- `packages/<name>/default.nix` holds one application each. Most export both a system module and a Home Manager module, and a shared `packages/` entry point imports them all. Sway, waybar, rofi and neovim have subdirectories with their own `modules/` or `plugins/`.
- Theming is centralised. `options/theme.nix` declares a `theme` option set (colors, icons, backgrounds), and `options/themes/tokyonight.nix` fills it in. Packages read colors from `config.theme` rather than hardcoding them.
- Neovim (`packages/neovim/`) is built with nixvim. `default.nix` evaluates a base config (`baseConfig.nix` plus always-on plugin modules) and exposes it as `packages.neovim`. Optional LSP and AI modules are switched on through `lsp.*` and `ai.*` arguments, which `neovim-build` and the user config both use. Custom Lua lives in `packages/neovim/plugins/*/`. `packages/neovim/README.md` lists plugins and keymaps.
- Scripts (`scripts/`) define the rebuild helpers used by the dev shell. They are wired into `devShells.default` in `flake.nix`.
- Secrets are managed with sops-nix. `secrets/*.yaml` files are encrypted for the keys in `.sops.yaml`. Host-side wiring is in `hosts/B550I-AORUS-PRO-AX-rev-12/sops.nix`.

## Notes

- `nixos.qcow2`, `result` and `nixbuild-*` are build artifacts and are gitignored. Do not commit them.
