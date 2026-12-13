{ config, pkgs, ... }:

{
  imports = [
    ./disko.nix
    ./hardware.nix
    ../../users/g4ng
    ../../modules/theming/stylix
    ../../modules/programs/desktop/greetd
  ];

  age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  age.secrets.github_ssh = {
    file  = ../../secrets/github_ssh.age;
    owner = "g4ng";
  };

  # --- Módulos compartidos ---
  misc.allowUnfreeNames = [
    "claude-code"
    "corefonts"
    "nvidia-kernel-modules"
    "nvidia-settings"
    "nvidia-x11"
    "obsidian"
    "steam"
    "steam-original"
    "steam-run"
    "steam-unwrapped"
    "ttf-mscorefonts-installer"
    "vesktop"
    "vscode"
    "google-chrome"
  ];

  misc.audio.enable        = true;
  misc.bluetooth.enable    = true;
  misc.desktop-base.enable = true;
  misc.locale-es.enable    = true;
  misc.boot-systemd = {
    enable             = true;
    configurationLimit = 10;
    timeout            = 15;
  };

  # --- NVIDIA ---
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    open = false;                      # driver propietario (cerrado); el abierto daba problemas gráficos en juegos
    modesetting.enable = true;
    nvidiaSettings = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true; # apaga la 3060 cuando no se usa
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId  = "PCI:0:2:0";       # 00:02.0 UHD Graphics
      nvidiaBusId = "PCI:1:0:0";       # 01:00.0 RTX 3060
    };
  };

  hardware.graphics.enable = true;

  # --- Batería ---
  services.power-profiles-daemon.enable = true;

  # --- Discos extraíbles (Dolphin/Solid los lista y monta vía udisks2) ---
  services.udisks2.enable = true;

  # --- Escritorio: niri + Noctalia, login con greetd (tuigreet) ---
  programs.niri.enable = true;
  programs.noctalia = {
    enable                     = true;
    recommendedServices.enable = true; # NetworkManager, bluetooth, upower, power-profiles
  };

  # --- Paquetes ---
  environment.systemPackages = with pkgs; [
    claude-code
    opencode
    btop
    xwayland-satellite
    kdePackages.polkit-kde-agent-1
    ffmpeg
    obsidian
    vesktop
    unzip
    google-chrome
    # Gestor de archivos (niri no trae ninguno)
    kdePackages.dolphin
    kdePackages.kio-extras
    kdePackages.ffmpegthumbs
    kdePackages.ark # comprimir/extraer desde el menú contextual de Dolphin
  ];

  programs.steam.enable   = true;
  programs.firefox.enable = true;

  programs.nix-ld.enable    = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    curl
    glib
  ];

  virtualisation.podman.enable = true;

  # --- Wireshark ---
  # Crea el grupo "wireshark" y da a dumpcap las capabilities necesarias
  # para capturar sin root.
  programs.wireshark = {
    enable  = true;
    package = pkgs.wireshark;   # GUI (Qt); el default es wireshark-cli
  };
  users.users.g4ng.extraGroups = [ "wireshark" ];

  # --- Home Manager ---
  home-manager = {
    useGlobalPkgs       = true;
    useUserPackages     = true;
    backupFileExtension = "backup";
    users.g4ng.imports  = [
      ../../users/g4ng/dots/common.nix
      ../../users/g4ng/dots/desktop.nix
    ];
  };

  system.stateVersion = "26.05";
}
