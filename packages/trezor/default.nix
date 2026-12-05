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
          description = builtins.readFile ./docs/programs.trezor-suite.enable.md;
        };
        package = lib.mkPackageOption pkgs "trezor-suite" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.trezor-suite.enable [
        config.programs.trezor-suite.package
      ];
    };
}
