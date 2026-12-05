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
        enable = lib.mkEnableOption "ProtonMail Desktop application";
        package = lib.mkPackageOption pkgs "protonmail-desktop" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.protonmail-desktop.enable [
        config.programs.protonmail-desktop.package
      ];
    };
}
