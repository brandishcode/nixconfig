{ ... }:

{
  flake.homeModules.waybar = { lib, config, ... }: {
    config = lib.mkIf config.programs.waybar.tnv-addons.myDefaults {
      programs.waybar.settings.mainBar."bluetooth" = {
        format = lib.concatStrings [
          ''<span size="large" color="${config.theme.colors.green}" weight="bold"></span>''
          "<span> {status}</span>"
        ];
        format-disabled = "";
        format-connected = lib.concatStrings [
          ''<span size="large" color="${config.theme.colors.green}"></span>''
          "<span> {num_connections} connected</span>"
        ];
        tooltip-format = "{controller_alias}\t{controller_address}";
        tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
        on-click = "rofi-bluetooth";
      };
    };
  };
}
