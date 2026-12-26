{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # Boot & Kernel
  # ============================================================================
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader = {
      systemd-boot.enable = false;
      efi.canTouchEfiVariables = true;

      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = true;
      };
    };
  };

  # ============================================================================
  # Nix Settings & Store Optimization
  # ============================================================================
  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
  };

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
      extra-trusted-public-keys = [ "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0=" ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  # ============================================================================
  # Localization & Timezone
  # ============================================================================
  time.timeZone = "Asia/Kolkata";

  time.hardwareClockInLocalTime = true;
  i18n = {
    defaultLocale = "en_US.UTF-8";

    supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "en_IN/UTF-8"
    ];

    extraLocaleSettings = {
      LC_ADDRESS = "en_IN";
      LC_IDENTIFICATION = "en_IN";
      LC_MEASUREMENT = "en_IN";
      LC_MONETARY = "en_IN";
      LC_NAME = "en_IN";
      LC_NUMERIC = "en_IN";
      LC_PAPER = "en_IN";
      LC_TELEPHONE = "en_IN";
      LC_TIME = "en_IN";
    };
  };

  # ============================================================================
  # Networking & Firewall (firewalld backend)
  # ============================================================================
  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    nftables.enable = true;

    firewall = {
      enable = true;
      backend = "firewalld";
    };
  };

  services.firewalld.enable = true;

  # ============================================================================
  # Hardware, Graphics & Power Management (ASUS ROG + NVIDIA)
  # ============================================================================
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };

  services = {
    blueman.enable = true;
    asusd.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;

    cardwired = {
      enable = true;
      settings = {
        experimental_nvidia_block = true;
        battery_auto_switch = true;
      };
    };
  };

  # ============================================================================
  # Audio (PipeWire)
  # ============================================================================
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ============================================================================
  # Desktop Environment, Display & Theming (Niri + Hyprland + MangoWc + Dux Shell)
  # ============================================================================
  services.xserver = {
    videoDrivers = [ "nvidia" ];

    xkb = {
      layout = "us";
      variant = "";
    };
  };

  programs.mango.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.niri.enable = true;

  programs.dank-material-shell = {
    enable = true;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };
  };

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };

  qt.enable = true;

  environment.variables = {
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    noto-fonts
    noto-fonts-color-emoji
  ];

  # ============================================================================
  # System Services, Security & Storage
  # ============================================================================
  security.polkit.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  virtualisation.podman = {
    enable = true;

    # Enable Docker-compatible API
    dockerCompat = true;

    # Create /etc/containers/registries.conf
    defaultNetwork.settings.dns_enabled = true;
  };

  services = {
    gvfs.enable = true;
    udisks2.enable = true;
    gnome.gnome-keyring.enable = true;
    flatpak.enable = true;
  };

  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "aviral" ];
  virtualisation.virtualbox.host.enableExtensionPack = true;
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # ============================================================================
  # Gaming & Applications
  # ============================================================================
  programs = {
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      gamescopeSession.enable = true;
    };

    gamemode.enable = true;
    nix-ld.enable = true;

    localsend = {
      enable = true;
      openFirewall = true;
      package = pkgs.symlinkJoin {
        name = "localsend";
        paths = [ pkgs.localsend ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/localsend_app \
            --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath [ pkgs.zlib ]}
        '';
      };
    };
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
    };
  };

  # ============================================================================
  # System Packages
  # ============================================================================
  environment.systemPackages = with pkgs; [
    # Core CLI & Development
    git
    vim
    curl
    wget
    unzip
    btop
    fastfetch
    python3
    gcc
    gnumake

    # Hardware, Firewall & System Utilities
    asusctl
    brightnessctl
    lm_sensors
    resources
    ntfs3g
    flatpak
    libnotify
    wev
    xdg-user-dirs
    polkit_gnome
    seahorse
    xwayland-satellite
    firewalld
    firewalld-gui

    # Desktop & Theming
    adw-gtk3
    bibata-cursors
    kdePackages.qt6ct
    nautilus
    kitty
    pavucontrol
    easyeffects

    # Browsers & Communication
    brave
    vivaldi
    firefox
    google-chrome
    inputs.helium.packages.${pkgs.system}.default
    telegram-desktop

    # Productivity & Media
    vscode
    libreoffice
    eog
    spotify
    mpv
    heroic

    # Wrapped VLC to bypass global qt6ct theme overrides
    (symlinkJoin {
      name = "vlc";
      paths = [ vlc ];
      buildInputs = [ makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/vlc \
          --unset QT_QPA_PLATFORMTHEME \
          --unset QT_STYLE_OVERRIDE \
          --unset QT_PLUGIN_PATH \
          --unset QML2_IMPORT_PATH
      '';
    })
  ];

  # ============================================================================
  # User Accounts
  # ============================================================================
  users.users."aviral" = {
    isNormalUser = true;
    description = "Aviral Kumar";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "podman"
      "libvirtd"
    ];
    packages = with pkgs; [];
  };

  # Do not change this value after initial installation
  system.stateVersion = "26.05";
}
