{ ... }:

{
  flake.nixosModules.lutris = { ... }: {
    systemd.settings.Manager = {
      DefaultLimitNOFILE = 524288;
    };
    security.pam.loginLimits = [
      {
        domain = "developer";
        type = "hard";
        item = "nofile";
        value = "524288";
      }
    ];
  };
}
