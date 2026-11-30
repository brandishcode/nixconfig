{ ... }:

{
  imports = [
    # packages and applications
    ./bash
    ./calibre
    ./fastfetch
    ./foot
    ./git
    ./gnupg
    ./keepassxc
    ./librewolf
    ./neovim
    ./ranger
    ./rofi
    ./rofiBluetooth
    ./sddm
    ./ssh
    ./sway
    ./tmux
    ./trezor
    ./waybar
    ./yubikey
  ]
  ++ [
    # misc
    ./fonts.nix
    ./gtk.nix
    ./qt.nix
    ./pointerCursor.nix
  ];
}
