{
  self,
  withSystem,
  inputs,
  ...
}:

{
  flake.homeModules.user-developer =
    {
      pkgs,
      lib,
      nixosConfigurationName,
      ...
    }:
    {
      home.homeDirectory = "/home/developer";
      home.username = "developer";
      home.stateVersion = "26.11";
      xdg.autostart.enable = true;
      imports = [
        {
          config = {
            warnings =
              lib.optional (nixosConfigurationName == "none")
                "nixosConfigurationName is set to none, ignore if running as standalone Home Manager configurations";
            # home.sessionVariables lands in hm-session-vars.sh, which .bashrc sources,
            # so non-login shells (e.g. the neovim terminal) get it too.
            home.sessionVariables.NIXCONFIGURATION = lib.mkIf (
              nixosConfigurationName != "none"
            ) nixosConfigurationName;
          };
        }
        {
          home.packages = with pkgs; [
            qbittorrent
            lutris
            vlc
            dconf
          ];
        }
      ];
    };

  flake.homeConfigurations.developer = withSystem "x86_64-linux" (
    { pkgs, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = {
        system = "x86_64-linux";
        nixosConfigurationName = "none";
      };
      modules = [
        self.homeModules.user-developer
      ];
    }
  );
}
