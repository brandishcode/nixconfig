{ ... }:

{
  flake.homeModules.swayNixos = { lib, config, ... }: {
    config = lib.mkIf config.wayland.windowManager.sway.tnv-addons.myDefaults {
      wayland.windowManager.sway.config.assigns = {
        "0" = [
          (lib.mkIf config.wayland.windowManager.sway.tnv-addons.terminal.foot {
            app_id = "foot";
          })
        ];
        "1" = [
          {
            app_id = "youtube";
          }
        ];
        "5" = [
          {
            app_id = "proton-mail";
          }
        ];
      };
    };
  };
}
