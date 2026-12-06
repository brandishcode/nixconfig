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
        description = ''
          Personal add-ons for `programs.gpg`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.gpg`. When enabled, it sets `services.gpg-agent` to enable the agent with SSH support, using `pkgs.pinentry-egui` as the pinentry.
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
