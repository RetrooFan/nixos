{ lib, inputs, pkgs, ... }: {
  imports = [ ./apps.nix ];

  boot = {
    kernel.sysctl = {
      "vm.page-cluster" = 0;
      "vm.swappiness" = 180;
    };
  };

  environment = {
    etc = {
      "k3s-manifests/traefik-dashboard-config.yaml".text = builtins.readFile ../traefik-dashboard-config.yaml;

      "scripts/check-for-home-files" = {
        text = builtins.readFile ../scripts/check-for-home-files;
        mode = "0555";
      };
      "scripts/compare-and-copy-files" = {
        text = builtins.readFile ../scripts/compare-and-copy-files;
        mode = "0555";
      };
      "scripts/compare-files" = {
        text = builtins.readFile ../scripts/compare-files;
        mode = "0555";
      };
      "scripts/compare-files-dialog" = {
        text = builtins.readFile ../scripts/compare-files-dialog;
        mode = "0555";
      };
      "scripts/git-pull" = {
        text = builtins.readFile ../scripts/git-pull;
        mode = "0555";
      };

      "sources/set-exit-action".text           = builtins.readFile ../sources/set-exit-action;
      "sources/set-histfile".text              = builtins.readFile ../sources/set-histfile;
      "sources/set-prompt".text                = builtins.readFile ../sources/set-prompt;
      "bashrc.local".text                      = builtins.readFile ../bashrc.local;
      "file-paths".text                        = builtins.readFile ../file-paths;
      "htoprc".text                            = builtins.readFile ../htoprc;
      "tmux.conf".text                         = builtins.readFile ../tmux.conf;

      "homefiles/gitconfig".text               = builtins.readFile ../homefiles/gitconfig;
      "homefiles/tmux.conf".text               = builtins.readFile ../homefiles/tmux.conf;
      "homefiles/inputrc".text                 = builtins.readFile ../homefiles/inputrc;
      "homefiles/alacritty.toml".text          = builtins.readFile ../homefiles/alacritty.toml;
      "homefiles/lazygit.yml".text             = builtins.readFile ../homefiles/lazygit.yml;
      "homefiles/micro.bindings.json".text     = builtins.readFile ../homefiles/micro.bindings.json;
      "homefiles/micro.settings.json".text     = builtins.readFile ../homefiles/micro.settings.json;
      "homefiles/sublime.json".text            = builtins.readFile ../homefiles/sublime.json;
      "homefiles/vscode.extensions.json".text  = builtins.readFile ../homefiles/vscode.extensions.json;
      "homefiles/vscode.keybindings.json".text = builtins.readFile ../homefiles/vscode.keybindings.json;
      "homefiles/vscode.settings.json".text    = builtins.readFile ../homefiles/vscode.settings.json;
    };

    interactiveShellInit = ''
      export EDITOR="micro"
      export REPO_USER="nixos"
      export REPO_DIR="/etc/nixos"
    '';

    systemPackages = [ (pkgs.writeShellScriptBin "copy-config-to-home" (builtins.readFile ../copy-config-to-home)) ];
  };

  fileSystems."/boot".options = [ "fmask=0007" "dmask=0007" ]; # Zabezpieczenie partycji /boot
  i18n.defaultLocale = "pl_PL.UTF-8";

  nix = {
    registry.latest.flake          = inputs.nixpkgs-unstable;    # Żeby w terminalu było dostępne 'nix search latest <paczka>'
    registry.stable.flake          = inputs.nixpkgs;             # Żeby w terminalu było dostępne 'nix search stable <paczka>'
    registry.nixos-26_05.flake     = inputs.nixpkgs-26_05;       # Żeby w terminalu było dostępne 'nix search nixos-26_05 <paczka>'
    registry.nixos-22_11.flake     = inputs.nixpkgs-22_11;       # Żeby w terminalu było dostępne 'nix search nixos-22_11 <paczka>'
    settings.experimental-features = [ "nix-command" "flakes" ]; # Włączenie obsługi Flakes
  };

  nixpkgs.overlays = [
    (final: prev: {
      latest = import inputs.nixpkgs-unstable.outPath {   # Żeby w 'apps.nix' można było używać 'latest.<paczka>'
        system = final.stdenv.hostPlatform.system;
      };

      stable = import inputs.nixpkgs.outPath {            # Żeby w 'apps.nix' można było używać 'stable.<paczka>'
        system = final.stdenv.hostPlatform.system;
      };

      nixos-26_05 = import inputs.nixpkgs-26_05.outPath { # Żeby w 'apps.nix' można było używać 'nixos-26_05.<paczka>'
        system = final.stdenv.hostPlatform.system;
      };

      nixos-22_11 = import inputs.nixpkgs-22_11.outPath { # Żeby w 'apps.nix' można było używać 'nixos-22_11.<paczka>'
        system = final.stdenv.hostPlatform.system;
      };
    })
  ];

  programs = {
    nano = {
      enable = false;
      nanorc = builtins.readFile ../nanorc;
    };
  };

  security.sudo.wheelNeedsPassword = false;

  services = {
    earlyoom = {
      enable = true;
      freeSwapThreshold = 100;
      freeSwapKillThreshold = 100;

      extraArgs = [
        "-M" "32768"
        "--avoid" "^(systemd|sshd|dbus|bash|\\(sd-pam\\))"
      ];
    };

    k3s = {
      enable = true;
      role = "server";

      extraFlags = [
        "--kube-apiserver-arg=service-account-issuer=https://oidc.retroofan.dedyn.io"
        "--kube-apiserver-arg=anonymous-auth=true"
      ];
    };

    openssh = {
      enable = true;
      ports = [ 55627 ];

      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };
  };

  systemd.services.k3s = {
    preStart = ''
      mkdir -p /var/lib/rancher/k3s/server/manifests
      cp /etc/k3s-manifests/traefik-dashboard-config.yaml /var/lib/rancher/k3s/server/manifests/traefik-dashboard-config.yaml
    '';

    wantedBy = lib.mkForce [];
  };

  time.timeZone = "Europe/Warsaw";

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

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    memoryMax = 4608 * 1024 * 1024; # 4.5GiB
  };
}
