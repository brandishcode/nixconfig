| name | refactor-homemanager-package-modules |
|-|-|
| description | In a `nixconfig` repository, every changes/additions in `packages/**/default.nix`, convert it to a Home Manager module with a option and configuration structure. |


# Determining `nixconfig` repository.

Execute the `scripts/git-repository-name`, result should be `nixconfig`.

# Changes/additions in `packages/**/default.nix` and conversion.

Example of a change/addition: adding a new package `foot`.
The folder structure will be `packages/<package name>/default.nix`.

## Using an existing Home Manager option

For `foot`, you can install it using `programs.foot.enable`.
In this case extend the option by adding a boolean option `tnv-addons.myDefaults`.
Using this boolean option all existing options that was set will be safe guarded by `lib.mkIf programs.foot.tnv-addons.myDefaults`.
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
let
  cfg = config.programs.foot;
in {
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
let
  cfg = config.programs.qbittorrent;
in {
  options = {
    programs.qbittorrent = {
      enable = lib.mkEnableOption "install qbittorrent";
      package = lib.mkPackageOption pkgs "qbittorrent" { nullable = true; };
    };
  };
  
  config = {
    home.packages = lib.mkIf cfg.enable [ cfg.package ];
  };
}

```
