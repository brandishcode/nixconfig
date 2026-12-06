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
        description = builtins.readFile ./docs/programs.lutris.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.lutris.tnv-addons.myDefaults.md;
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
