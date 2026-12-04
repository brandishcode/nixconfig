{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbb = pkgs.writeShellScriptBin "nrbb" ''
      ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild build -p $1 --flake .#$2
    '';
  };
}
