{ self, ... }:

{
  flake.homeModules.user-developer = {
    imports = [
      self.homeModules.agentSkills
      self.homeModules.bash
      self.homeModules.calibre
      self.homeModules.fastfetch
      self.homeModules.fcitx5
      self.homeModules.fonts
      self.homeModules.foot
      self.homeModules.git
      self.homeModules.gnupg
      self.homeModules.gtk
      self.homeModules.keepassxc
      self.homeModules.librewolf
      self.homeModules.neovim
      self.homeModules.pointerCursor
      self.homeModules.protonmailDesktop
      self.homeModules.qt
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
