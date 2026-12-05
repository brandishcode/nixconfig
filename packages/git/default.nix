{ ... }:

{
  flake.homeModules.git =
    { lib, config, ... }:
    let
      cfg = config.programs.git;
    in
    {
      options.programs.git.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.git.tnv-addons.md;
        type = lib.types.submodule {
          options.gpgSigning = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.git.tnv-addons.gpgSigning.md;
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.git.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        sops.templates."gitconfig-extra".content = lib.mkMerge [
          ''
            [user]
            name = ${config.sops.placeholder."git/name"}
            email = ${config.sops.placeholder."git/email"}
          ''
          (lib.mkIf cfg.tnv-addons.gpgSigning "signingkey = ${config.sops.placeholder."git/signingkey"}")
        ];
        programs = {
          git = {
            settings = {
              init.defaultBranch = "main";
            };
            includes = [
              {
                path = config.sops.templates."gitconfig-extra".path;
              }
            ];
            signing = lib.mkIf cfg.tnv-addons.gpgSigning {
              format = "openpgp";
              signByDefault = true;
            };
          };
          gh.enable = true;
        };
      };
    };
}
