{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbb = pkgs.writeShellScriptBin "nrbb" ''
      ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild build --no-link --flake .#$1
    '';
  };
}
