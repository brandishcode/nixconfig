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
        description = "tnv gnupg addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.gpg` (gpg-agent with SSH support).
            '';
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
