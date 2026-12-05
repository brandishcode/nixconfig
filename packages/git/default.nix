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
        description = "tnv git addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.git` (identity, signing, gh).
            '';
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
          (lib.mkIf config.programs.gpg.enable "signingkey = ${config.sops.placeholder."git/signingkey"}")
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
            signing = lib.mkIf config.programs.gpg.enable {
              format = "openpgp";
              signByDefault = true;
            };
          };
          gh.enable = true;
        };
      };
    };
}
