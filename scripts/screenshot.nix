{ self, ... }:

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
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options = {
        programs.sway-screenshot = lib.mkOption {
          default = {
            enable = true;
            package = self.packages.${pkgs.stdenv.hostPlatform.system}.sway-screenshot;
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
