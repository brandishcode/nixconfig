{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbba = pkgs.writeShellScriptBin "nrbba" ''
      for host in $(${pkgs.nix}/bin/nix eval .#nixosConfigurations --apply builtins.attrNames --json | ${pkgs.jq}/bin/jq -r '.[]'); do
        ${pkgs.nix}/bin/nix build ".#nixosConfigurations.$host.config.system.build.toplevel" --no-link
      done
    '';
  };
}
