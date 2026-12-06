{ config, lib, ... }:

let
  interface01 = "vpn_ph";
  interface02 = "vpn_jp";
  interface03 = "vpn_sz";
  address = [
    "10.2.0.2/32"
    "2a07:b944::2:2/128"
  ];
  dns = [
    "10.2.0.1"
    "2a07:b944::2:1"
  ];
  killSwitch = interface: {
    postUp = ''
      iptables -I OUTPUT ! -o ${interface} -m mark ! --mark $(wg show ${interface} fwmark) -m addrtype ! --dst-type LOCAL -j REJECT  && ip6tables -I OUTPUT ! -o ${interface} -m mark ! --mark $(wg show ${interface} fwmark) -m addrtype ! --dst-type LOCAL -j REJECT
    '';
    preDown = ''
      iptables -D OUTPUT ! -o ${interface} -m mark ! --mark $(wg show ${interface} fwmark) -m addrtype ! --dst-type LOCAL -j REJECT && ip6tables -D OUTPUT ! -o ${interface} -m mark ! --mark $(wg show ${interface} fwmark) -m addrtype ! --dst-type LOCAL -j REJECT
    '';
  };
in
{
  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;

  networking.hostName = "nixos";
  networking.interfaces.enp3s0.ipv4.addresses = [
    {
      address = "172.22.1.120";
      prefixLength = 21;
    }
  ];
  networking.defaultGateway = {
    address = "172.22.0.1";
    interface = "enp3s0";
  };
  networking.nameservers = [ "8.8.8.8" ];
  networking.networkmanager.enable = true;

  networking.firewall.enable = false;
  networking.firewall.checkReversePath = false;

  networking.wg-quick.interfaces = {
    ${interface01} = {
      autostart = false;
      inherit address;
      inherit dns;
      privateKeyFile = config.sops.secrets."vpn/ph".path;
      peers = [
        {
          publicKey = "YHiExIkSK5Jqk/P6zO3UIDmf4B5NgClT2hqOXYCxD0g=";
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "188.214.125.162:51820";
          persistentKeepalive = 25;
        }
      ];
    }
    // (killSwitch interface01);
    ${interface02} = {
      autostart = false;
      inherit address;
      inherit dns;
      privateKeyFile = config.sops.secrets."vpn/jp".path;
      peers = [
        {
          publicKey = "bPm9LS4EuRi+cXob6bCu1PnRS/VXzHlJl/1jULep1Xw=";
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "138.199.21.215:51820";
          persistentKeepalive = 25;
        }
      ];
    }
    // (killSwitch interface02);
    ${interface03} = {
      autostart = false;
      inherit address;
      inherit dns;
      privateKeyFile = config.sops.secrets."vpn/sz".path;
      peers = [
        {
          publicKey = "R8TfZYSkUM30soIPOVpNsP35qCnnJvJJI9r/VxH5TkQ=";
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "146.70.226.226:51820";
          persistentKeepalive = 25;
        }
      ];
    }
    // (killSwitch interface03);
  };
}
