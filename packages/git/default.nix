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
        description = ''
          Personal add-ons for `programs.git`. This is `myDefaults`, and the `gpgSigning` enable option.
        '';
        type = lib.types.submodule {
          options.gpgSigning = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Signs commits with the gpg key. Adds the `signingkey` from the sops secret `git/signingkey` to `gitconfig-extra`, and sets `programs.git.signing` to OpenPGP with `signByDefault = true`.

              Only takes effect with `myDefaults`, because the `gitconfig-extra` template is set there. It is a dependency on gnupg.
            '';
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.git`. When enabled, it sets:

              - `sops.templates."gitconfig-extra"`, which sets `[user]` `name` and `email` from the sops secrets `git/name` and `git/email`.
              - `programs.git.settings.init.defaultBranch` to `main`.
              - `programs.git.includes` to include the generated `gitconfig-extra`.
              - `programs.gh.enable` to `true`.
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
