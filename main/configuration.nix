{ config, pkgs, inputs, lib, ... }:

{
  imports = [ 
    ./hardware-configuration.nix   
    ./bashrc.nix
  ];
  
  services.flatpak.enable = true;
   
  #For my speakers
  hardware.enableAllFirmware = true;

  #Brightness Control
  hardware.brillo.enable = true;
  
  environment.variables = {
    GTK_USE_PORTAL = "1";
    MOZ_ENABLE_WAYLAND = "1";       
    NIXOS_OZONE_HWACCEL = "1";  
    STEAM_FORCE_DESKTOPUI_SCALING = "1.5";
  };
  
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: with pkgs; [ curl ];
    };
  };

  virtualisation.vmware.host.enable = true;

  services.mongodb = {
    enable = true;
    package = pkgs.mongodb-ce; 
  };

  zramSwap = {  
    enable = true;
    algorithm = "zstd";   # Best compression/speed balance (2026 standard)
    memoryPercent = 50;   # Uses up to 50% of RAM for the swap area
    priority = 100;       # Ensures it is used before any physical swap (Highest Priority)
  };


  programs.dconf.enable = true;

#  programs.dconf.profiles.user.databases = [{
#    settings = {
#      "org/gnome/desktop/interface" = {
#      text-scaling-factor = 1.25; 
#      };
#    };
#  }];


  security.pam.services.hyprlock = {
    fprintAuth = false;
  };

  programs.niri.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  nixpkgs.overlays = [
    (final: prev: {
      libfprint = prev.libfprint.overrideAttrs (oldAttrs: {
        src = pkgs.fetchFromGitHub {
          owner = "vojtapl";
          repo = "libfprint";
          rev = "main";
          hash = "sha256-CsXC5GboGN6O330o5d0TXrOTugA69UIm4/3tLK6QyAc=";
        };
        patches = [ ];
      });

      fprintd = prev.fprintd.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          (pkgs.fetchpatch {
            url = "https://raw.githubusercontent.com/vojtapl/synaTudorMiS/main/libfprint/fprintd-load-store-persistent-data-from-device.patch";
            hash = "sha256-6WqjlioGvR15GHOuGHqo8Vg2qrwZKMPq/9+0VFAO8hw=";
          })
        ];
      });
    })
  ];

  services.fprintd.enable = true;
  security.pam.services.sudo.fprintAuth = true;
  security.pam.services.login.fprintAuth = pkgs.lib.mkForce true;
  

  # Enable graphics and 32-bit support for Steam
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  # Optimize system performance during gameplay
  programs.gamemode.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; 
    dedicatedServer.openFirewall = true; 
  };

  programs.gamescope.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  #For my speakers
  boot.kernelParams = [ "snd_intel_dspcfg.dsp_driver=3" ];

  networking.hostName = "Karan2"; 

  services.gnome.gnome-keyring.enable = true;
  
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
  };

  networking.networkmanager = {
    enable = true;
  };
    
  networking.nameservers = ["1.1.1.1"];

  programs.nm-applet.enable = true;
  security.polkit.enable = true;
  services.dbus.enable = true;
  services.dbus.implementation = "broker";

  

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;


  time.timeZone = "America/New_York";
 
  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.enable = true;

  #services.displayManager.sddm.wayland.enable = true;
  #services.displayManager.ly.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  #services.greetd = {
  #  enable = true;
  #  settings = {
  #    default_session = {
  #      # We point it to the directories where .desktop files live
  #      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${pkgs.hyprland}/share/wayland-sessions:${pkgs.gnome-session}/share/wayland-sessions";
  #      user = "greeter";
  #    };
  #  };
  #};


  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };


  users.users.karanxs = {
    isNormalUser = true;
    description = "Karan Shome";
    extraGroups = [ "networkmanager" "wheel" "vmware" "video" "audio" "input" ];
    packages = with pkgs; [
    ];
  };  


  xdg.portal = {
    enable = true;
    extraPortals = lib.mkForce [ 
      pkgs.xdg-desktop-portal-gtk 
      pkgs.xdg-desktop-portal-hyprland 
    ];
    config.common.default = [ "hyprland" "gtk"];
    config.common."org.freedesktop.impl.portal.Settings" = [ "gtk" ];
  };

  #GNOME PRINTER SHIT
  systemd.settings.Manager = {
    DefaultTimeoutStopSec = "10s";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono

    #For Omnissa
    dejavu_fonts
    freefont_ttf
    liberation_ttf
    noto-fonts
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      monospace = [ "JetBrains Mono" ];
      sansSerif = [ "DejaVu Sans" ];
      serif = [ "DejaVu Serif" ];
    };
  };

  environment.systemPackages = with pkgs; [
    # Emergency tools
    emacs
    vim
    git
    wget
    curl
    unrar
    appimage-run
    openssl

    # Hardware Control
    fprintd

    # System Essentials
    pciutils
    usbutils
    powertop

    #CS460
    omnissa-horizon-client
    openconnect
    networkmanagerapplet
    (networkmanager-openconnect.override { withGnome = true; })
    polkit_gnome
    sqlitebrowser
  ];

  nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 30d";
  };
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true; 

  home-manager.users.karanxs = {
    imports = [ 
      ./packages.nix 
      ./edex.nix 
    ];
  };

  specialisation = {
    windows.configuration = {
      home-manager.users.karanxs = lib.mkForce {
        imports = [ 
          ./packages.nix 
          ./home-windows.nix 
        ];
      };
    };

    mac.configuration = {
      home-manager.users.karanxs = lib.mkForce {
        imports = [ 
          ./packages.nix 
          ./home-mac.nix 
        ];
      };
    };
  };
  system.stateVersion = "25.05"; 

  environment.etc."current-nixos".source = ./.;
}
