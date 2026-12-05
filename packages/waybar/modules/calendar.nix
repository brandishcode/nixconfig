{ ... }:
{
  flake.homeModules.waybar =

    { lib, config, ... }:

    {
      config = lib.mkIf config.programs.waybar.tnv-addons.myDefaults {
        programs.waybar.settings.mainBar."clock#calendar" = {
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          format = lib.concatStrings [
            ''<span size="large" color="${config.theme.colors.green}" weight="bold"> </span>''
            "<span> {0:%Y/%m/%d}</span>"
          ];
          calendar = {
            mode = "year";
            "mode-mon-col" = 3;
            "weeks-pos" = "right";
            "on-scroll" = 1;
            format = {
              months = ''<span color="${config.theme.colors.white}"><b>{}</b></span>'';
              days = ''<span color="${config.theme.colors.white}"><b>{}</b></span>'';
              weeks = ''<span color="${config.theme.colors.green}"><b>W{}</b></span>'';
              weekdays = ''<span color="${config.theme.colors.yellow}"><b>{}</b></span>'';
              today = ''<span color="${config.theme.colors.red}"><b><u>{}</u></b></span>'';
            };
          };
        };
      };
    };
}
