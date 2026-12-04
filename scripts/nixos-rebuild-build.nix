{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbb = pkgs.writeShellScriptBin "nrbb" ''
      ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild build --flake .#$1
    '';
  };
}
