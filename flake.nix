{
  description = "Konfiguracja NixOS dla Oracle Cloud Ampere A1";

  inputs = {
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-26_05.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-22_11.url = "github:nixos/nixpkgs/nixos-22.11";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.nixos-vps-old = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux"; # Dla maszyn Ampere A1 (ARM) musi być aarch64-linux
      specialArgs = { inherit inputs; }; # Aby udostępnić 'inputs' w modulach

      modules = [
        ./nix/nixos-vps-old-hw.nix
        ./nix/common.nix
        ./nix/nixos-vps-old.nix
        ./nix/apps.nix
      ];
    };

    nixosConfigurations.nixos-vps-staging = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux"; # Dla maszyn Ampere A1 (ARM) musi być aarch64-linux
      specialArgs = { inherit inputs; }; # Aby udostępnić 'inputs' w modulach

      modules = [
        "${nixpkgs}/nixos/modules/virtualisation/oci-common.nix"
        ./nix/common.nix
        ./nix/nixos-vps-staging.nix
        ./nix/apps.nix
      ];
    };

    nixosConfigurations.nixos-vps-prod = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux"; # Dla maszyn Ampere A1 (ARM) musi być aarch64-linux
      specialArgs = { inherit inputs; }; # Aby udostępnić 'inputs' w modulach

      modules = [
        "${nixpkgs}/nixos/modules/virtualisation/oci-common.nix"
        ./nix/common.nix
        ./nix/nixos-vps-prod.nix
        ./nix/apps.nix
      ];
    };
  };
}
