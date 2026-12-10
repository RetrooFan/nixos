{ lib, inputs, ... }: {
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = true;
  };

  networking = {
    firewall.enable = false;
    hostName = "Oracle-VPS-0";
    networkmanager.enable = true;
    useDHCP = lib.mkDefault true; # Kluczowe dla chmury: upewnia się, że DHCP zadziała niezależnie od NM
  };

  programs.ssh.startAgent = true;
}
