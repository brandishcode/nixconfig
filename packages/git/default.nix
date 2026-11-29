{ ... }:

{
  flake.homeModules.git =
    { lib, config, ... }:
    {
      config = {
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
            enable = true;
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
          gh = {
            enable = true;
          };
        };
      };
    };
}
