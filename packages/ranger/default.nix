{ withSystem, ... }:

{
  perSystem = { pkgs, ... }: {
    packages.ranger = pkgs.ranger.overrideAttrs (old: {
      postPatch = old.postPatch + ''
        sed -i '/pdf)/,/exit 1;;/ s/^\([[:space:]]*\)/\1#/' ranger/data/scope.sh
        sed -i '/# video\/\*)/,/exit 1;;/ s/\([[:space:]]*\)# /\1/' ranger/data/scope.sh
        sed -i '/# application\/pdf)/,/&& exit 6 || exit 1;;/ s/\([[:space:]]*\)## /\1/' ranger/data/scope.sh
      '';
    });
  };

  flake.homeModules.ranger =
    {
      pkgs,
      system,
      config,
      lib,
      ...
    }:
    let
      cfg = config.programs.ranger;
    in
    {
      options.programs.ranger.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Personal add-ons for `programs.ranger`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.ranger`. When enabled, it sets:

              - `package` to `packages.ranger`, which is ranger with `scope.sh` patched so PDF and video previews work.
              - `extraConfig` to use sixel image previews and the preview script.
              - `extraPackages` to `ffmpegthumbnailer` and `poppler-utils`.
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.ranger = {
          package = withSystem system ({ self', ... }: self'.packages.ranger);
          extraConfig = ''
            set preview_images_method sixel
            set use_preview_script true
          '';
          extraPackages = with pkgs; [
            ffmpegthumbnailer
            poppler-utils
          ];
        };
      };
    };
}
