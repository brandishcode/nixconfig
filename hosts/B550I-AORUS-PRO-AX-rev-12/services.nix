{ pkgs, ... }:

{
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.mpd = {
    enable = true;
    settings.music_directory = "/documents/nixos/music";
    settings.bind_to_address = "any";
    user = "developer";
    # settings = ''
    #   audio_output {
    #     type "pipewire"
    #     name "My pipewire output"
    #   }
    # '';
  };

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main.capslock = "henkan";
    };
  };

  services.xserver.desktopManager.runXdgAutostartIfNone = true;
  services.udev.packages = with pkgs; [
    vial
    via
  ];

  services.openssh.enable = true;
  services.pcscd.enable = true;
}
