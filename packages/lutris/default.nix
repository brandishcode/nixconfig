{ ... }:

{
  imports = [ ./modules ];
  flake.homeModules.lutris =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.lutris;
    in
    {
      options.programs.lutris.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Personal add-ons for `programs.lutris`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.lutris`. When enabled, it sets:

              - `extraPackages`: `winetricks` and `umu-launcher`, added to the Lutris environment so Wine prefixes can be configured with winetricks and games can be started through umu.
              - `runners.wine.settings.runner`: the Wine runner uses `GE-Proton11-16` as its version and the prefix `.lutrixwine` in the home directory. `dxvk` is enabled. `battleye` and `eac` are disabled, and `fsync` is disabled.

              The NixOS module in `packages/lutris/modules/` is not controlled by this option. The host imports it whether or not `myDefaults` is enabled. It sets the open file limit to 524288, which the [NixOS wiki Lutris page](https://wiki.nixos.org/wiki/Lutris) gives for esync compatibility, in the section "Using Esync":

              - `systemd.settings.Manager.DefaultLimitNOFILE = 524288;`: raises the default open file limit for the systemd manager, so services started by systemd inherit it. The wiki shows this setting for esync and does not explain why it is needed alongside the PAM limit below.
              - `security.pam.loginLimits` with `domain = "developer"`, `type = "hard"`, `item = "nofile"`, `value = "524288"`: sets the same hard limit for the `developer` user at login. The wiki shows this with the placeholder `yourusername`, and it does not explain it either.
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.lutris = {
          extraPackages = with pkgs; [
            winetricks
            umu-launcher
          ];
          runners.wine = {
            settings.runner = {
              version = "GE-Proton11-16";
              prefix = ".lutrixwine";
              dxvk = true;
              battleye = false;
              eac = false;
              fsync = false;
            };
          };
        };
      };
    };
}
