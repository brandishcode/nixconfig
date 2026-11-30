{ ... }:

{
  flake.homeModules.ssh = { lib, config, ... }: {
    config = {
      programs.ssh = {
        enable = true;
        settings = {
          "github.com" = {
            identityFile = lib.mkIf config.programs.git.enable config.sops.secrets."git/ssh".path;
          };
        };
        enableDefaultConfig = false;
        settings."*" = {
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
}
