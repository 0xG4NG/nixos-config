{ pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
    ../../users/g4ng
    ../../modules/programs/gaming
    ../../modules/programs/keyboard/qmk
    ../../modules/programs/keyboard/vial
  ];

  # --- Paquetes unfree permitidos ---
  misc.allowUnfreeNames = [
    "claude-code"
    "obsidian"
    "steam"
    "steam-original"
    "steam-run"
    "steam-unwrapped"
    "vesktop"
    "vial"
  ];

  # --- Módulos del sistema compartidos ---
  misc.audio.enable     = true;
  misc.bluetooth.enable = true;
  misc.desktop.enable   = true;
  misc.locale-es.enable = true;
  misc.boot-systemd = {
    enable             = true;
    configurationLimit = 10;
    timeout            = 15;
  };

  # --- Módulos opt-in ---
  misc.gaming.enable = true;
  misc.vial.enable   = true;

  # --- Hardware / drivers ---
  boot.initrd.kernelModules     = [ "amdgpu" ];
  services.xserver.videoDrivers = [ "amdgpu" ];

  hardware.keyboard.qmk.enable = true;
  hardware.qmk = {
    enable = true;
    users  = [ "g4ng" ];
    devices = [
      { name = "TBK Mini Splinky"; vid = "a8f8"; pid = "1828"; }
    ];
  };
  hardware.tbk-mini.enable = true;

  powerManagement.cpuFreqGovernor = "schedutil";

  # --- Servicios ---
  services.openssh = {
    enable        = true;
    openFirewall  = false; # no exponer SSH externamente
    settings.PasswordAuthentication = false;
  };

  virtualisation.podman.enable = true; # para distrobox

  programs.nix-ld.enable    = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    curl
    glib
  ];

  # --- Paquetes sueltos ---
  environment.systemPackages = with pkgs; [
    # Utilidades de sistema y deploy
    nixos-anywhere
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    btop-rocm
    htop
    unzip
    ffmpeg

    # Apps
    obsidian
    vesktop
    chromium
    darktable
    obs-studio
    freecad

    # Dev
    claude-code
    distrobox
    ilspycmd
  ];

  # --- Home Manager ---
  home-manager = {
    useGlobalPkgs       = true;
    useUserPackages     = true;
    backupFileExtension = "backup";
    users.g4ng.imports  = [ ../../users/g4ng/dots/common.nix ];
  };

  system.stateVersion = "25.11";
}
