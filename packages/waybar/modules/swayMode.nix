{ ... }:
{
  flake.homeModules.waybar =
    { lib, config, ... }:
    {
      config = lib.mkIf config.programs.waybar.tnv-addons.myDefaults {
        programs.waybar.settings.mainBar."sway/mode" = {
          format = lib.concatStrings [
            ''<span size="large" color="${config.theme.colors.green}" weight="bold"> </span>''
            "<span> {}</span>"
          ];
          align = 1;
        };
      };
    };
}
