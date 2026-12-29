{ ... }: {
  imports = [
    ./nixos-vps-old-hw.nix
    ./common.nix
  ];

  networking.hostName = "nixos-vps-old";
  system.stateVersion = "26.05"; # Startowa wersja systemu, nie wolno usuwać, ani zmieniac!

# --------------------------------------------------------------------------------------------------

  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = true;
  };

  networking = {
    firewall.enable = false;
    networkmanager.enable = true;
    useDHCP = lib.mkDefault true; # Kluczowe dla chmury: upewnia się, że DHCP zadziała niezależnie od NM
  };
}
