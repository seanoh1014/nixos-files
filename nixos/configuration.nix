# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, lib, ... }:

{
  imports =
    [ ./niri.nix # Comment out this line to remove Niri system integration.
      # ./dwm.nix # Uncomment this line to restore X11/DWM system integration.
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" ];

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Unicode display does not require every glibc locale. Keep only the two
  # locales used by this English/Korean setup.
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "ko_KR.UTF-8/UTF-8"
  ];

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ohsean = {
    isNormalUser = true;
    description = "ohsean";
    extraGroups = [ "networkmanager" "wheel" "audio" "video" "docker" "gamemode" ];
    packages = with pkgs; [];
    # Keep user services (hermes-agent) running after logout.
    linger = true;
  };



  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    keyd # `keyd bind` for play's per-window Caps/Ctrl remap
    git
    brightnessctl
    # Codex must find its sandbox helper through a system-owned PATH entry.
    bubblewrap
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  #services.pcscd.enable = true;
  #programs.gnupg.agent = {
  #  enable = true;
  #  enableSSHSupport = true;
  #};

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    # require public key authentication for better security
    settings.PasswordAuthentication = false;
    settings.KbdInteractiveAuthentication = false;
  #PermitRootLogin = "yes";
  };
  # rtkit is optional but recommended
  #security.rtkit.enable = true;
  #services.pipewire = {
  #  enable = true;
  #  alsa.enable = true;
  #  alsa.support32Bit = true;
  #  pulse.enable = true;
  # If you want to use JACK applications, uncomment this
  #  jack.enable = true;
  #};
  environment.interactiveShellInit = ''
    alias vim='nvim'
  '';

  #sound.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Compress inactive memory in RAM to reduce out-of-memory pressure.
  zramSwap.enable = true;

  hardware.bluetooth = {
    enable = true;
  };

  services.blueman.enable = true;

  services.flatpak.enable = true;

  services.tailscale.enable = true;

  #programs.light.enable = true;
  # `play` runs games under gamemoderun: performance CPU governor while a game is open.
  programs.gamemode.enable = true;
  programs.zsh.enable = true;
  users.users.ohsean.shell = pkgs.zsh;

  boot.extraModprobeConfig = ''
    options snd slots=snd-hda-intel
  '';

  i18n = {
    inputMethod = {
      enable = true;
      type = "kime";
      #type = "ibus";
      #ibus.engines = with pkgs.ibus-engines; [ hangul ];
    };
  };

  security = {
    sudo = {
      enable = true;
    };
    doas = {
      enable = true;
      wheelNeedsPassword = false;
      extraRules = [{
        users = [ "ohsean" ];
        keepEnv = true;
        persist = true;
      }
      # `play` turns off keyd's Caps/Ctrl remap while a game window is focused.
      {
        users = [ "ohsean" ];
        noPass = true;
        cmd = "/run/current-system/sw/bin/keyd";
        args = [ "bind" "capslock=capslock" "leftcontrol=leftcontrol" ];
      }
      {
        users = [ "ohsean" ];
        noPass = true;
        cmd = "/run/current-system/sw/bin/keyd";
        args = [ "bind" "capslock=leftcontrol" "leftcontrol=leftcontrol" ];
      }
      {
        users = [ "ohsean" ];
        noPass = true;
        cmd = "/run/current-system/sw/bin/keyd";
        args = [ "bind" "reset" ];
      }];
    };
    rtkit.enable = true;
  };

  # docker
  virtualisation.docker.enable = true;
  # Start dockerd on first use through docker.socket instead of at boot.
  virtualisation.docker.enableOnBoot = false;

  #dns
  services.resolved = {
    enable = true;
  #  settings.Resolve.DNS = ''
  #    [Resolve]
  #    DNS=45.90.28.0#31c977.dns.xnextdn.io
  #    DNS=2a07:a8c0::#31c977.dns.nextdns.io
  #    DNS=45.90.30.0#31c977.dns.nextdns.io
  #    DNS=2a07:a8c1::#31c977.dns.nextdns.io
  #    DNSOverTLS=yes
  #  '';
  #  dnsovertls = "true";
  #  dnssec = "true";
  };

  networking.extraHosts =
  ''
   # 127.0.0.1 example.com
   #127.0.0.1 nextdns.io
  '';
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  xdg.portal.config.common.default = "gtk";
  # Allow WebHID access.
  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="0521", MODE="0660", GROUP="users", TAG+="uaccess"
  '';
  #services.udev.extraRules = builtins.readFile ../home-manager/dotfiles/99-batify.rules;

  

  #services.xserver.synaptics.enable = true;

  #environment.shells = with pkgs; [ zsh ];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  # networking.firewall = rec {
  #  allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
  #  allowedUDPPortRanges = allowedTCPPortRanges;
  #};

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.11"; # Did you read the comment?
  #nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };
}
