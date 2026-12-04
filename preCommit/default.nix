{ self, ... }:

{
  perSystem = { pkgs, ... }: {
    pre-commit.settings.hooks.nixfmt.enable = true;
    pre-commit.settings.hooks.nixos-rebuild = {
      enable = true;
      name = "Create a Nixos configuration";
      stages = [ "post-commit" ];
      always_run = true;
      entry = "${
        self.packages.${pkgs.stdenv.hostPlatform.system}.nrbb
      }/bin/nrbb B550I-AORUS-PRO-AX-rev-12";
    };
  };
}
