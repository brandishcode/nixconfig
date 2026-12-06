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
        description = ''
          Personal add-ons for `programs.rofi`. This is `myDefaults`, and the `terminal.foot` enable option.
        '';
        type = lib.types.submodule {
          options.terminal.foot = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Sets rofi's `terminal` to `foot`, by adding `terminal = "foot"` to `programs.rofi.settings`.

              Only takes effect with `myDefaults`. It is a dependency on foot.
            '';
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.rofi`. When enabled, it sets:

              - `package` to `pkgs.rofi`.
              - `theme` to the Tokyo Night theme from `packages.rofi-theme-tokyo-night`.
              - `settings`: the `drun,window,run` modes, Papirus-Dark icons, display formats, location, and custom key bindings.
            '';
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
