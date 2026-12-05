{ ... }:

{
  flake.homeModules.trezor =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options.programs.trezor-suite = {
        enable = lib.mkEnableOption "Trezor Suite";
        package = lib.mkPackageOption pkgs "trezor-suite" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.trezor-suite.enable [
        config.programs.trezor-suite.package
      ];
    };
}
