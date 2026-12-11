{config, pkgs, inputs, lib, ... }:
{
  # ================================
  # IMPORTS
  # ================================
  imports = [
    ./hardware-configuration.nix
    ./bash_configuration.nix
    ./hyprland.nix
    ../config/themes/stylix.nix
    ./zen3.nix
  ];

  # ================================
  # BOOT CONFIGURATION
  # ================================
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "amneziawg" ];
    kernelParams = [ "amd_pstate=active" ];
    extraModulePackages = [ 
      config.boot.kernelPackages.amneziawg
    ];
    binfmt.emulatedSystems = [ "aarch64-linux" ];
    
    kernel.sysctl = {
      "vm.swappiness" = 150;          # zram is RAM-speed, so swap eagerly
      "vm.page-cluster" = 0;          # no swap read-ahead, good for zram
      "vm.watermark_boost_factor" = 0;
    };
  };

  # ================================
  # HARDWARE
  # ================================
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      libvdpau-va-gl
      libva
      libva-vdpau-driver
      mesa
    ];
  };

  
  hardware.bluetooth.enable = true;
  
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100;
    memoryPercent = 100;
  };
  
  swapDevices = [{
    device = "/swapfile";
    size = 4 * 1024;
    priority = 10;
  }];

  # Enable the CUPS printing service
   services.printing.enable = true;

  # Declaratively add the remote printer
   hardware.printers.ensurePrinters = [
    {
      name = "EPSON_L3230_Series";
      location = "Network Printer";
      description = "Epson L3230 Series (WiFi)";
      deviceUri = "ipp://192.168.1.1:631/printers/EPSON_L3230_Series";
      model = "everywhere";
    }
  ];
  
  systemd.services.ensure-printers = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };


  # ================================
  # SYSTEM IDENTITY & LOCALIZATION
  # ================================
  networking.hostName = "nixos-sebastian";
  time.timeZone = "Europe/Brussels";
  
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS        = "ro_RO.UTF-8";
      LC_IDENTIFICATION = "ro_RO.UTF-8";
      LC_MEASUREMENT    = "ro_RO.UTF-8";
      LC_MONETARY       = "ro_RO.UTF-8";
      LC_NAME           = "ro_RO.UTF-8";
      LC_NUMERIC        = "ro_RO.UTF-8";
      LC_PAPER          = "ro_RO.UTF-8";
      LC_TELEPHONE      = "ro_RO.UTF-8";
      LC_TIME           = "ro_RO.UTF-8";
    };
  };

  # ================================
  # NETWORKING & FIREWALL
  # ================================
  networking = {
    networkmanager = {
      enable = true;
      wifi.powersave = true;
      insertNameservers = [ "1.1.1.1" "1.0.0.1" ];
    };

    firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
      allowedUDPPorts = [ ];
      trustedInterfaces = [ "tun0" "wg0" ];
      checkReversePath = "loose";
    };

    nftables = {
      enable = true;
      tables.killswitch = {
        family = "inet";
        content = ''
          chain output {
            type filter hook output priority 0; policy accept;

            oifname "lo" accept
            oifname "wg0" accept

            meta mark 0xca6c accept

            ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16, 224.0.0.0/4, 255.255.255.255 } accept
            ip6 daddr { fe80::/10, fc00::/7, ff00::/8 } accept

            udp dport 53 ip daddr { 1.1.1.1, 1.0.0.1 } accept
            tcp dport 53 ip daddr { 1.1.1.1, 1.0.0.1 } accept

            reject
          }
        '';
      };
    };
  };

  # ================================
  # SYSTEMD SERVICES (AmneziaWG)
  # ================================
  # Type=simple so boot never waits on the VPN. The script retries
  # awg-quick every 5s until DNS/network are up, then idles to keep
  # the service "active" so ExecStop can bring the tunnel down.
  systemd.services.awg-wg0 = {
    description = "AmneziaWG tunnel wg0";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    startLimitIntervalSec = 0;

    script = ''
      until ${pkgs.amneziawg-tools}/bin/awg-quick up /etc/amnezia/wg0.conf; do
        echo "awg-quick up failed, retrying in 5s" >&2
        sleep 5
      done
      exec ${pkgs.coreutils}/bin/sleep infinity
    '';

    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      RestartSec = 5;
      ExecStop = "-${pkgs.amneziawg-tools}/bin/awg-quick down /etc/amnezia/wg0.conf";
    };
  };

  # ================================
  # POWER MANAGEMENT & LAPTOP
  # ================================
  powerManagement.enable = true;

  services.auto-cpufreq = {
    enable = true;
    settings = {
      battery = {
        governor = "powersave";
        energy_performance_preference = "balance_performance"; # Fast & efficient (no lag)
        turbo = "auto";                                       # Allow quick boosts when needed
      };
      charger = {
        governor = "performance";
        energy_performance_preference = "performance";
        turbo = "auto";
      };
    };
  };


  services.upower.enable = true;
  services.fstrim.enable = true;

  # ================================
  # SERVICES
  # ================================
  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    xserver = {
      enable = false;
      xkb = { layout = "us"; variant = ""; };
    };

    greetd = {
      enable = true;
      settings.default_session = {
        command = "tuigreet --time --remember --cmd start-hyprland";
        user = "sebastian";
      };
    };

    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = true;
        PermitRootLogin = "no";
      };
    };

    blueman.enable = true;
    flatpak.enable = true;
    gvfs.enable = true;
    tumbler.enable = true;
    power-profiles-daemon.enable = false;

    logind = {
      settings = {
        Login = {
          HandlePowerKey = "ignore";
          HandleLidSwitch = "ignore";
        };
      };
    };
  };

  # ================================
  # USERS
  # ================================
  users.users.sebastian = {
    isNormalUser = true;
    description = "Sebastian";
    extraGroups = [
      "networkmanager"
      "wheel"
      "git"
      "android-tools"
      "storage"
      "input"
      "libvirtd"
      "docker"
    ];
  };

   # ================================
   # VIRTUALIZATION
   # ================================
   virtualisation = {
     docker.enable = true;
     docker.enableOnBoot = false;
     libvirtd = {
       enable = true;
       qemu = {
         package = pkgs.qemu_kvm;
         runAsRoot = true;
         swtpm.enable = true;
       };
     };
   };

  # ================================
  # PROGRAMS
  # ================================
  programs = {
    thunar.enable = true;
    nix-ld.enable = true;
    virt-manager.enable = true;
    dconf.enable = true;
  };

  # ================================
  # SYSTEM PACKAGES
  # ================================
  environment.systemPackages = with pkgs; [
    inputs.prismlauncher-cracked.packages.${pkgs.stdenv.hostPlatform.system}.prismlauncher
    thunar-archive-plugin
    telegram-desktop
    thunar-volman
    tree-sitter
    gcc
    clang-tools
    firefox
    file-roller
    file
    p7zip
    unrar
    unzip
    zip
    neovim
    foot
    fastfetch
    tuigreet
    libnotify
    imv
    pavucontrol
    vscodium
    git
    git-repo
    android-tools
    android-studio
    python3
    curl
    wget
    deluge
    distrobox
    qemu-utils
    usbutils
    woeusb-ng
    ntfs3g
    discord
    nodejs_24
    scrcpy
    amneziawg-tools
    jadx
    jdk25
    wireshark
    codex
    yt-dlp
    cifs-utils
    whatsapp-electron
  ];

  # ================================
  # SYSTEM CORE
  # ================================
  security.rtkit.enable = true;
  security.pam.services.hyprlock = {};
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  nixpkgs.config = {
    allowUnfree = true;
    android_sdk.accept_license = true;
    permittedInsecurePackages = [
    ];
  };

  system.stateVersion = "25.11";
}
