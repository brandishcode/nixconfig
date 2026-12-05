{ ... }:

{
  flake.homeModules.rofi-bluetooth =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      options.programs.rofi-bluetooth = {
        enable = lib.mkOption {
          default = false;
          example = true;
          type = lib.types.bool;
          description = builtins.readFile ./docs/programs.rofi-bluetooth.enable.md;
        };
        package = lib.mkPackageOption pkgs "rofi-bluetooth" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.rofi-bluetooth.enable [
        config.programs.rofi-bluetooth.package
      ];
    };
}
