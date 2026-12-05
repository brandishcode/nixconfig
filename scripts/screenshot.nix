{ withSystem, ... }:

{
  perSystem =
    { pkgs, ... }:
    let
      screenshot = pkgs.writeShellScriptBin "sway-screenshot" ''
        ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" $1
      '';
    in
    {
      packages.sway-screenshot = screenshot;
    };

  flake.homeModules.swayScreenshot =
    {
      system,
      lib,
      config,
      ...
    }:
    {
      options = {
        programs.sway-screenshot = lib.mkOption {
          default = {
            enable = true;
            package = withSystem system ({ self', ... }: self'.packages.sway-screenshot);
          };
          type = lib.types.attrs;
          description = ''
            Screenshot script using `grim` and `slurp`
          '';
        };
      };

      config = {
        home.packages = lib.mkIf config.programs.sway-screenshot.enable [
          config.programs.sway-screenshot.package
        ];
      };
    };
}
