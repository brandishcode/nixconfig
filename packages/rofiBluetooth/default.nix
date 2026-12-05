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
        enable = lib.mkEnableOption "Bluetooth manager (rofi-bluetooth)";
        package = lib.mkPackageOption pkgs "rofi-bluetooth" { nullable = true; };
      };

      config.home.packages = lib.mkIf config.programs.rofi-bluetooth.enable [
        config.programs.rofi-bluetooth.package
      ];
    };
}
