{ ... }:

{
  imports = [ ./modules ];

  flake.homeModules.waybar =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      cfg = config.programs.waybar;
    in
    {
      options.programs.waybar.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.waybar.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.waybar.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.waybar = {
          settings = {
            mainBar = {
              layer = "top";
              position = "bottom";
              height = 35;
              output = [
                "DP-1"
                "HDMI-A-2"
                "HDMI-A-1"
              ];
              modules-left = [
                "tray"
                "pulseaudio"
              ];
              modules-center = [
                "sway/mode"
                "sway/workspaces"
              ];
              modules-right = [
                "disk#root"
                "disk#home"
                "disk#development"
                "disk#documents"
                "memory"
                "network"
                "bluetooth"
                "clock#calendar"
                "clock"
              ];
            };
          };
          style = pkgs.replaceVars ./style.css {
            foreground = config.theme.colors.foreground;
            green = config.theme.colors.green;
            magenta = config.theme.colors.magenta;
            red = config.theme.colors.red;
          };
        };
      };
    };
}
