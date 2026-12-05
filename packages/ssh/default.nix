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
        description = builtins.readFile ./docs/programs.ssh.tnv-addons.md;
        type = lib.types.submodule {
          options.githubIdentity = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.ssh.tnv-addons.githubIdentity.md;
          };
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.ssh.tnv-addons.myDefaults.md;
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
