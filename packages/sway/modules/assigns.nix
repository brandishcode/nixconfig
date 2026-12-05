{ ... }:

{
  flake.homeModules.swayNixos = { lib, config, ... }: {
    config = lib.mkIf config.wayland.windowManager.sway.tnv-addons.myDefaults {
      wayland.windowManager.sway.config.assigns = {
        "0" = [
          (lib.mkIf config.programs.foot.enable {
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
