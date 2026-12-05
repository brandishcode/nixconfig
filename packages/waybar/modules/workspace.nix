{ ... }:

{
  flake.homeModules.waybar =
    { config, lib, ... }:
    {
      config = lib.mkIf config.programs.waybar.tnv-addons.myDefaults {
        programs.waybar.settings.mainBar."sway/workspaces" = {
          disable-scroll = true;
          all-outputs = true;
          format = ''<span size="x-large">{icon}</span>'';
          format-icons = {
            "0" = " ";
            "1" = "󰗃 ";
            "2" = "󰌆";
            "5" = "󰛮";
            "9" = "󱝆 ";
          };
        };
      };
    };
}
