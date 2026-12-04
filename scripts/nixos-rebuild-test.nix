{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.nrbt = pkgs.writeShellScriptBin "nrbt" ''
      ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild test --flake .#B550I-AORUS-PRO-AX-rev-12
    '';
  };
}
