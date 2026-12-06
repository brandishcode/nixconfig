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
        enable = lib.mkOption {
          default = false;
          example = true;
          type = lib.types.bool;
          description = ''
            Installs Trezor Suite, using `programs.trezor-suite.package`.
          '';
        };
        package = lib.mkPackageOption pkgs "trezor-suite" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.trezor-suite.enable [
        config.programs.trezor-suite.package
      ];
    };
}
