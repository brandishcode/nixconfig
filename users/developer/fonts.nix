{ ... }:

{
  flake.homeModules.user-developer = { pkgs, ... }: {
    home.packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.iosevka
    ];
  };
}
