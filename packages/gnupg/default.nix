{ ... }:

{
  flake.homeModules.gnupg =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.programs.gpg;
    in
    {
      options.programs.gpg.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.gpg.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.gpg.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        services.gpg-agent = {
          enable = true;
          enableSshSupport = true;
          pinentry.package = pkgs.pinentry-egui;
        };
      };
    };
}
