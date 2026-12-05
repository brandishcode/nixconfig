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
        description = "tnv ssh addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.ssh`.
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.ssh = {
          enableDefaultConfig = false;
          settings = {
            "github.com" = {
              identityFile = lib.mkIf config.programs.git.enable config.sops.secrets."git/ssh".path;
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
