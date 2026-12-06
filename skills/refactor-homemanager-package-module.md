| name | refactor-homemanager-package-modules |
|-|-|
| description | In a `nixconfig` repository, every change or addition in `packages/**` (the `default.nix` and its `modules/` files), convert it to a Home Manager module with an option and configuration structure. |


# Determining `nixconfig` repository.

Run the `git-repository-name` script from the `format-commit-message` skill (`~/.claude/skills/format-commit-message/scripts/git-repository-name`). The result should be `nixconfig`.

# Changes/additions in `packages/**` and conversion.

Example of a change/addition: adding a new package `foot`.
The folder structure will be `packages/<package name>/default.nix`, with optional `packages/<package name>/modules/*.nix` files. Both are in scope.

## Using an existing Home Manager option

For `foot`, you can install it using `programs.foot.enable`.
In this case extend the option by adding a boolean option `tnv-addons.myDefaults`.
Using this boolean option all existing options that was set will be safe guarded by `lib.mkIf cfg.tnv-addons.myDefaults`.
Refer to example below.

Before:

```nix
programs.foot.settings = {
  main = {
    dpi-aware = "yes";
    font = "Fira Code:size=11";
    term = "xterm-256color";
  };
  mouse = {
    hide-when-typing = "yes";
  };
};
```

After:

```nix
{ lib, config, ... }:
let
  cfg = config.programs.foot;
in {
  options.programs.foot.tnv-addons = lib.mkOption {
    default = { };
    description = ''
      Personal add-ons for `programs.foot`. Currently this is `myDefaults`.
    '';
    type = lib.types.submodule {
      options.myDefaults = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = ''
          Applies personal defaults to `programs.foot`. When enabled, it sets:
          - `settings.main`: ...
        '';
      };
    };
  };

  config = {
    programs.foot.settings = lib.mkIf cfg.tnv-addons.myDefaults {
      main = {
        dpi-aware = "yes";
        font = "Fira Code:size=11";
        term = "xterm-256color";
      };
      mouse = {
        hide-when-typing = "yes";
      };
    };
  };
}
```

The option declaration is required. Without it, `cfg.tnv-addons.myDefaults` does not exist.

## Using non-existing Home Manager option

For `qbittorrent`, you can install it by `home.packages = [ pkgs.qbittorrent ]`.
In this case create new option `programs.qbittorrent`.
Refer to example below.

Before:

```nix
home.packages = [ pkgs.qbittorrent ];
```

After:

```nix
{ lib, pkgs, config, ... }:
let
  cfg = config.programs.qbittorrent;
in {
  options = {
    programs.qbittorrent = {
      enable = lib.mkOption {
        default = false;
        example = true;
        type = lib.types.bool;
        description = ''
          Installs qBittorrent, using `programs.qbittorrent.package`.
        '';
      };
      package = lib.mkPackageOption pkgs "qbittorrent" { nullable = true; };
    };
  };

  config = {
    home.packages = lib.mkIf cfg.enable [ cfg.package ];
  };
}
```

Use `lib.mkOption` for `enable`, not `lib.mkEnableOption`, so the description can be written inline.

## Types that were `attrs`

Some packages first had a `lib.types.attrs` option. Replace it with `enable` and `package`, as in the `protonmail-desktop` and `rofi-bluetooth` packages:

```nix
options.programs.protonmail-desktop = {
  enable = lib.mkOption {
    default = false;
    example = true;
    type = lib.types.bool;
    description = ''
      Installs Proton Mail Desktop, using `programs.protonmail-desktop.package`.
    '';
  };
  package = lib.mkPackageOption pkgs "protonmail-desktop" { nullable = true; };
};

config.home.packages = lib.mkIf cfg.enable [ cfg.package ];
```

A package that installs several packages (for example `yubikey`) keeps one `enable` and installs all of them under it.

## Dependency options

When an option needs another package or option, do not read that package's `enable` directly. Add a `tnv-addons` submodule option instead, and let the user config pass the value in.

For `ssh`:

```nix
options.programs.ssh.tnv-addons = lib.mkOption {
  default = { };
  description = ''
    Personal add-ons for `programs.ssh`. Currently this is `githubIdentity` and `myDefaults`.
  '';
  type = lib.types.submodule {
    options.githubIdentity = lib.mkOption {
      default = false;
      example = true;
      type = lib.types.bool;
      description = ''
        Adds the GitHub identity to `programs.ssh`. Requires `programs.git.enable`.
      '';
    };
  };
};
```

Then `users/developer/programs.nix` sets it, for example `githubIdentity = config.programs.git.enable;`. Document the dependency in the option's description, and name only the packages this package uses.

## Wiring the package in `users/developer/programs.nix`

For each converted package, move `enable = true` into `users/developer/programs.nix` and set `tnv-addons.myDefaults = true`:

```nix
programs.foot = {
  enable = true;
  tnv-addons.myDefaults = true;
};
```

Set any dependency options in the same block, for example `tnv-addons.terminal.foot = config.programs.foot.enable;`.

## Verification

1. Before editing, build the host and keep the output path as the baseline:
   `nix build --no-link --print-out-paths '.#nixosConfigurations.B550I-AORUS-PRO-AX-rev-12.config.system.build.toplevel'`.
   (`nixos-rebuild build` does not accept `--print-out-paths`.)
2. After each package, run `nix fmt` and the same build. The output path must match the baseline.
3. At the end, `nix store diff-closures <baseline> <new>` must show no differences. The refactor must not change the built system.
4. Check edited files for byte-level changes. A rewrite can replace Nerd Font private-use glyphs (such as U+F422) with plain spaces. Compare with `git show HEAD:<file>` and restore any lost glyphs.

## Git

- Flakes ignore untracked files. Run `git add -N` on new `modules/` files before building, or the build cannot read them.
- Stage only the refactor's files. Leave unrelated working-tree changes alone.
- Do not bypass signing with `--no-gpg-sign`. If signing fails (for example, a cancelled pinentry), stop and ask the user to unlock the key.
- Commit as one commit or one per package, as the user asks. Write the message with the `format-commit-message` skill.

## Documenting a package

Do not add a `README.md` or a `docs/` folder to a package. Option documentation lives in the option descriptions, written inline in `default.nix` as Nix indented strings (`description = '' ... '';`). The only exception is `packages/neovim/README.md`.

### Writing a description

- Put the description on the option itself, in `default.nix` or the `modules/` file that declares the option.
- For a `tnv-addons` parent option, say what the sub-options are.
- For an `enable` option, use `lib.mkOption` (not `lib.mkEnableOption`) with `default = false; example = true; type = lib.types.bool;` and a one-line description.

### What a description says

- State what the option does when it is enabled. List the settings it sets, and name the dependency for any option that needs another package or option.
- Describe each setting in the terms a reader needs: the value, what it does, and why it is there.
- Do not say where the code lives (`default.nix`, `flake.homeModules.*`, `modules/`).
- Do not say which options are enabled elsewhere in the repository (for example in `users/developer/programs.nix`).
- When another package is a dependency, name only the packages this package uses.

### Home Manager modules in `modules/`

When a package has a `modules/` folder whose files are applied by the package's options, document what those files set, not the folder. Put the list in the parent option's description. For example, the sway `myDefaults` description lists each keybinding mode and workspace assign.

### NixOS modules

Each NixOS setting must have a stated reason, with a link to the NixOS wiki (`https://wiki.nixos.org/...`) that documents it. Put this in the description of the option that turns the setting on. For each setting, give:

- the NixOS option and its value,
- why it is needed,
- the wiki page that covers it.

If the wiki does not explain a setting, say so. Do not invent a reason.

If the NixOS module is not tied to an option (for example, `services.udisks2` in `calibre`), document it in the closest parent option's description and state that the host applies it whether or not the option is enabled.

If a package has no option at all (for example, `sddm`), put the reasons in comments next to each setting, and say in the final message that the package has no option to document.
