{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbsp = pkgs.writeShellScriptBin "nrbsp" ''
      ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild switch -p $1 --flake .#$2
    '';
  };
}
