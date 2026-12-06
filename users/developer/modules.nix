{ self, ... }:

{
  flake.homeModules.user-developer = {
    imports = [
      self.homeModules.agentSkills
      self.homeModules.bash
      self.homeModules.calibre
      self.homeModules.fastfetch
      self.homeModules.fcitx5
      self.homeModules.foot
      self.homeModules.git
      self.homeModules.gnupg
      self.homeModules.keepassxc
      self.homeModules.librewolf
      self.homeModules.lutris
      self.homeModules.neovim
      self.homeModules.protonmailDesktop
      self.homeModules.ranger
      self.homeModules.rofi
      self.homeModules.rofi-bluetooth
      self.homeModules.ssh
      self.homeModules.swayNixos
      self.homeModules.swayScreenshot
      self.homeModules.theme
      self.homeModules.theme-tokyonight
      self.homeModules.tmux
      self.homeModules.trezor
      self.homeModules.waybar
      self.homeModules.yubikey
    ];
  };
}
