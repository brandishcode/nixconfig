{ ... }:

{
  perSystem = { self', ... }: {
    pre-commit.settings.hooks.nixfmt.enable = true;
    pre-commit.settings.hooks.nixos-rebuild = {
      enable = true;
      name = "Create every NixOS configurations in repository flake";
      stages = [ "pre-push" ];
      always_run = true;
      entry = "${self'.packages.nrbba}/bin/nrbba";
    };
  };
}
