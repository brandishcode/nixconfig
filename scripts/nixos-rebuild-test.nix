{ ... }:

{
  perSystem =
    { pkgs, ... }:
    let
      root_run = pkgs.callPackage ./shared/run-root.nix { };
    in
    {
      packages.nrbt = pkgs.writeShellScriptBin "nrbt" ''
        set -eu
        source "${root_run}/bin/run-root"
        echo "Testing ''${NIXCONFIGURATION}"
        run_root ${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild test --flake .#''${NIXCONFIGURATION}
      '';
    };
}
