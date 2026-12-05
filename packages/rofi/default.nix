{ withSystem, ... }:

{
  imports = [ ./modules ];
  flake.homeModules.rofi =
    {
      pkgs,
      system,
      config,
      lib,
      ...
    }:
    let
      cfg = config.programs.rofi;
    in
    {
      options.programs.rofi.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.rofi.tnv-addons.md;
        type = lib.types.submodule {
          options.terminal.foot = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.rofi.tnv-addons.terminal.foot.md;
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.rofi.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.rofi = {
          package = pkgs.rofi;
          theme = "${
            withSystem system ({ self', ... }: self'.packages.rofi-theme-tokyo-night)
          }/share/rofi/themes/tokyo-night/tokyonight.rasi";
          settings = {
            modi = "drun,window,run";
            icon-theme = "Papirus-Dark";
            show-icons = true;
            drun-display-format = "{icon} {name}";
            location = 0;
            disable-history = false;
            sidebar-mode = false;
            display-drun = " ";
            display-run = " ";
            display-window = " ";

            kb-row-up = "Up,Control+k";
            kb-row-left = "Left,Control+h";
            kb-row-right = "Right,Control+l";
            kb-row-down = "Down,Control+j";

            kb-accept-entry = "Control+z,Control+y,Return,KP_Enter";

            kb-remove-to-eol = "";
            kb-move-char-back = "Control+b";
            kb-remove-char-back = "BackSpace";
            kb-move-char-forward = "Control+f";
            kb-mode-complete = "Control+o";
          }
          // lib.optionalAttrs cfg.tnv-addons.terminal.foot { terminal = "foot"; };
        };
      };
    };
}
