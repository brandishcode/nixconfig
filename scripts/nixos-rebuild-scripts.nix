let
  adminRequest = ''
    if [ "$(id -u)" -ne 0 ]; then
      exec sudo "$0" "$@"
    fi
  '';
in

{
  nixosRebuildTest =
    { writeShellScriptBin }:
    writeShellScriptBin "nrbt" (
      adminRequest
      + ''
        nixos-rebuild test --flake .#B550I-AORUS-PRO-AX-rev-12
      ''
    );
  nixosRebuildSwitchProfile =
    { writeShellScriptBin }:
    writeShellScriptBin "nrbsp" (
      adminRequest
      + ''
        nixos-rebuild switch -p $1 --flake .#B550I-AORUS-PRO-AX-rev-12
      ''
    );
  nixosRebuildBuild =
    { writeShellScriptBin }:
    writeShellScriptBin "nrbb" ''
      nixos-rebuild build --flake .#B550I-AORUS-PRO-AX-rev-12
    '';
}
