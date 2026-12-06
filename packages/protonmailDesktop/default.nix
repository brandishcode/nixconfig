{ ... }:

{
  flake.homeModules.protonmailDesktop =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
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

      config.home.packages = lib.mkIf config.programs.protonmail-desktop.enable [
        config.programs.protonmail-desktop.package
      ];
    };
}
