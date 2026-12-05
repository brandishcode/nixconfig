{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    wireguard-tools
    cdrtools
    alsa-utils
    pulseaudio
  ];

  environment.variables = {
    # GTK_IM_MODULE = "fcitx";
    # QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    GLFW_IM_MODULE = "fcitx";
    XDG_CURRENT_DESKTOP = "sway";
  };
}
