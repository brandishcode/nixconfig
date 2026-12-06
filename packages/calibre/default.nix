{ withSystem, ... }:

let
  tweaks = {
    text = ''
      {
        "title_series_sorting": "strictly_alphabetic",
        "save_template_title_series_sorting": "strictly_alphabetic"
      }
    '';
    force = true;
  };
  saveToDisk = {
    text = ''
      {
        "asciiize": false,
        "formats": "all",
        "replace_whitespace": false,
        "save_cover": true,
        "save_extra_files": true,
        "send_template": "library/{author_sort}/{title} - {authors}",
        "send_timefmt": "%b, %Y",
        "single_dir": false,
        "template": "{author_sort}/{title}/{title} - {authors}",
        "timefmt": "%b, %Y",
        "to_lowercase": false,
        "update_metadata": true,
        "write_opf": true
      }
    '';
    force = true;
  };
in
{
  imports = [ ./modules ];

  perSystem =
    { pkgs, ... }:
    let
      noDRM_DeDRM = pkgs.fetchzip {
        name = "noDRM-DeDRM_tools";
        url = "https://github.com/noDRM/DeDRM_tools/releases/download/v10.0.9/DeDRM_tools_10.0.9.zip";
        hash = "sha256-3gMzURkI6U7tU3CDiK4Y81xGH0YxrMIVt2dt3JRpih4=";
        stripRoot = false;
      };
      calibreInitialize = pkgs.writeShellScript "calibre-initialize" ''
        if ! ${pkgs.calibre}/bin/calibre-customize -l | grep -w DeDRM; then
          ${pkgs.calibre}/bin/calibre-customize -a ${noDRM_DeDRM}/DeDRM_plugin.zip
        fi

        if ! ${pkgs.calibre}/bin/calibre-customize -l | grep -w "Obok DeDRM"; then
          ${pkgs.calibre}/bin/calibre-customize -a ${noDRM_DeDRM}/Obok_plugin.zip
        fi
      '';
    in
    {
      packages.calibre = pkgs.symlinkJoin {
        name = "calibre";
        paths = [ pkgs.calibre ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/calibre --run ${calibreInitialize}
        '';
      };
    };

  # Per user definitions
  flake.homeModules.calibre =
    {
      system,
      config,
      lib,
      ...
    }:
    let
      cfg = config.programs.calibre;
    in
    {
      options.programs.calibre.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Personal add-ons for `programs.calibre`. Currently this is `myDefaults`.

          NixOS setting, applied by the host whether or not this option is enabled:

          - `services.udisks2.enable = true` and `services.udisks2.mountOnMedia = true`.

          Why it is needed: calibre sends books to USB e-readers, and udisks2 is the service that mounts removable drives. The [NixOS wiki Calibre page](https://wiki.nixos.org/wiki/Calibre) suggests this configuration for USB devices. The page says you "might have to" set it, so treat it as a recommendation rather than a hard requirement. The [NixOS wiki Sway page](https://wiki.nixos.org/wiki/Sway) also lists `services.udisks2.enable` for USB auto-mounting.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.calibre`. When enabled, it sets:

              - `programs.calibre.package` to the wrapped calibre from `packages.calibre`. On first launch the wrapper installs the DeDRM and Obok DeDRM plugins.
              - `xdg.configFile."calibre/tweaks.json"` (title and series sorting).
              - `xdg.configFile."calibre/save_to_disk.py.json"` (save-to-disk template and options).
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.calibre.package = withSystem system ({ self', ... }: self'.packages.calibre);
        xdg.configFile = {
          "calibre/tweaks.json" = tweaks;
          "calibre/save_to_disk.py.json" = saveToDisk;
        };
      };
    };
}
