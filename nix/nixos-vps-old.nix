{ lib, inputs, ... }: {
  imports = [
    ./nixos-vps-old-hw.nix
    ./common.nix
  ];

  networking.hostName = "nixos-vps-old";

  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = true;
  };

  networking = {
    firewall.enable = false;
    networkmanager.enable = true;
    useDHCP = lib.mkDefault true; # Kluczowe dla chmury: upewnia się, że DHCP zadziała niezależnie od NM
  };

  programs.ssh.startAgent = true;

  system.stateVersion = "26.05"; # Startowa wersja systemu, nie wolno usuwać, ani zmieniac!
}
