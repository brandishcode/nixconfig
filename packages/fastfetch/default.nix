{ ... }:

{
  flake.homeModules.fastfetch =
    { config, lib, ... }:
    let
      cfg = config.programs.fastfetch;
    in
    {
      options.programs.fastfetch.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.fastfetch.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.fastfetch.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.fastfetch = {
          settings = {
            modules = [
              "os"
              "host"
              "kernel"
              "lm"
              "wm"
              "terminal"
              "shell"
              "editor"
            ];
          };
        };
      };
    };
}
