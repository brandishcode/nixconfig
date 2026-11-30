{ ... }:

{
  flake.homeModules.swayNixos = { lib, config, ... }: {
    config =
      let
        modifier = "${config.wayland.windowManager.sway.config.modifier}";
      in
      {
        wayland.windowManager.sway = lib.mkMerge [
          {
            config.keybindings = lib.mkOptionDefault {
              "${modifier}+a" = "mode \"$media_launcher\"";
            };
            config.modes."$media_launcher" = {
              "v" = "exec vlc; mode default";
              "Escape" = "mode default";
              "Return" = "mode default";
            };
            config.modes."$proton_launcher" = {
              "Escape" = "mode default";
              "Return" = "mode default";
            };
          }
          (lib.mkIf config.programs.librewolf.enable {
            extraConfigEarly = ''
              set $media_launcher Launch: [l]ibrewolf [v]lc
            '';
            config.modes."$media_launcher" = {
              "l" = "exec librewolf --name youtube -P youtube; mode default";
            };
          })
          (lib.mkIf config.programs.protonmail-desktop.enable {
            extraConfigEarly = ''
              set $proton_launcher Launch: proton[m]ail
            '';
            config.keybindings = lib.mkOptionDefault {
              "${modifier}+p" = "mode \"$proton_launcher\"";
            };
            config.modes."$proton_launcher" = {
              "m" = "exec proton-mail; mode default";
            };
          })
        ];
      };
  };
}
