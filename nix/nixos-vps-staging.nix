{ lib, inputs, ... }: {
  imports = [
    "${modulesPath}/virtualisation/oci-common.nix"
    ./common.nix
  ];

  networking.hostName = "nixos-vps-staging";

  system.stateVersion = "26.05"; # Startowa wersja systemu, nie wolno usuwać, ani zmieniac!
}
