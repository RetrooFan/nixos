{ inputs, ... }: {
  networking = {
    hostName = "Oracle-VPS-1";
  };

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ]; # Włączenie obsługi Flakes
  };

  nixpkgs.overlays = [
    (final: prev: {
      # Żeby w 'apps.nix' można było używać 'latest.<paczka>'
      latest = import inputs.nixpkgs-unstable.outPath {
        system = final.stdenv.hostPlatform.system;
      };

      # Żeby w 'apps.nix' można było używać 'stable.<paczka>'
      stable = import inputs.nixpkgs.outPath {
        system = final.stdenv.hostPlatform.system;
      };

      # Żeby w 'apps.nix' można było używać 'nixos-22_11.<paczka>'
      nixos-22_11 = import inputs.nixpkgs-22_11.outPath {
        system = final.stdenv.hostPlatform.system;
      };
    })
  ];

  security.sudo.wheelNeedsPassword = false;

  services = {
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };
  };

  system.stateVersion = "26.05"; # Startowa wersja systemu, nie wolno usuwać, ani zmieniac!

  users = {
    users.nixos = {
      description = "NixOS";
      extraGroups = [ "wheel" ];
      isNormalUser = true;
      openssh.authorizedKeys.keys = [
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDIQlxYmv7CyUcZlHVIgiZrby/4g8+cDqtB1dMhhn9Co2/PlLyo1et4HhdEMEOS5G/9GT9sW1LDQbOI0Vpp3GtAOlDLyPrr/V7rP3WwGvs7JcS49cjs+/nfkyoUpJXz6J39bxpMDxhMb4krqPvOLFlxq6gmwMjREDaUen9wGi/0W+FLCK1a908n5sLx5BoE4TSBoqgOiu71TMRC5Cs40i7rHDFF16UL09XHRoA5sXrvwH949yKGfC2ThSsOXJ/6GPUFysAbY4e8zScHKAELFJQOgMiT6yE2N8SP3TU8BM2Q4Dms80VlSQKzVNtm2JcxQ8HWBth59+C6P0fwQYIoSYVH ThinkPadT460p"
      ];
    };
  };
}
