{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages.git-repository-name = pkgs.writeShellScriptBin "git-repository-name" ''
      ${pkgs.coreutils}/bin/basename "$(${pkgs.git}/bin/git remote get-url origin)" .git
    '';
  };
}
