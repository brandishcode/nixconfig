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
        description = ''
          Personal add-ons for `programs.fastfetch`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.fastfetch`. When enabled, it sets `settings.modules` to `os`, `host`, `kernel`, `lm`, `wm`, `terminal`, `shell` and `editor`.
            '';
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
