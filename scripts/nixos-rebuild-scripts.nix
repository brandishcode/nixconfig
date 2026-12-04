let
  adminRequest = ''
    if [ "$(id -u)" -ne 0 ]; then
      exec sudo "$0" "$@"
    fi
  '';
in

{
  nixosRebuildTest =
    { writeShellScriptBin, nixos-rebuild-ng }:
    writeShellScriptBin "nrbt" (
      adminRequest
      + ''
        ${nixos-rebuild-ng}/bin/nixos-rebuild test --flake .#B550I-AORUS-PRO-AX-rev-12
      ''
    );
  nixosRebuildSwitchProfile =
    { writeShellScriptBin, nixos-rebuild-ng }:
    writeShellScriptBin "nrbsp" (
      adminRequest
      + ''
        ${nixos-rebuild-ng}/bin/nixos-rebuild switch -p $1 --flake .#B550I-AORUS-PRO-AX-rev-12
      ''
    );
  nixosRebuildBuild =
    { writeShellScriptBin, nixos-rebuild-ng }:
    writeShellScriptBin "nrbb" ''
      ${nixos-rebuild-ng}/bin/nixos-rebuild build --flake .#B550I-AORUS-PRO-AX-rev-12
    '';
}
