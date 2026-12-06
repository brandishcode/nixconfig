{ ... }:

{
  flake.homeModules.ssh =
    { lib, config, ... }:
    let
      cfg = config.programs.ssh;
    in
    {
      options.programs.ssh.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Personal add-ons for `programs.ssh`. This is `myDefaults`, and the `githubIdentity` enable option.
        '';
        type = lib.types.submodule {
          options.githubIdentity = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Sets `IdentityFile` for `github.com` to the sops secret `git/ssh`.

              Only takes effect with `myDefaults`, because the `github.com` block is set there. It is a dependency on git.
            '';
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.ssh`. When enabled, it sets:

              - `enableDefaultConfig` to `false`.
              - `settings."*"`: `ForwardAgent`, `AddKeysToAgent`, `Compression`, keepalive, `HashKnownHosts`, `UserKnownHostsFile`, and the `ControlMaster`, `ControlPath` and `ControlPersist` settings.
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.ssh = {
          enableDefaultConfig = false;
          settings = {
            "github.com" = {
              identityFile = lib.mkIf cfg.tnv-addons.githubIdentity config.sops.secrets."git/ssh".path;
            };
            "*" = {
              ForwardAgent = false;
              AddKeysToAgent = "no";
              Compression = false;
              ServerAliveInterval = 0;
              ServerAliveCountMax = 3;
              HashKnownHosts = false;
              UserKnownHostsFile = "~/.ssh/known_hosts";
              ControlMaster = "no";
              ControlPath = "~/.ssh/master-%r@%n:%p";
              ControlPersist = "no";
            };
          };
        };
      };
    };
}
