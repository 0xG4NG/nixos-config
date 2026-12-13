{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
    ../../users/g4ng
  ];

  # --- Módulos compartidos ---
  # El servidor es headless: sin audio, sin bluetooth, sin escritorio.
  misc.locale-es.enable = true;
  misc.boot-systemd = {
    enable  = true;
    timeout = 3;
  };

  # --- SSH ---
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin        = "prohibit-password";
    };
  };

  networking.firewall.allowedTCPPorts = [ 22 ];

  # --- Secretos ---
  # g4ng_password se gestiona en users/g4ng/default.nix via age.secrets

  # --- Home Manager (solo herramientas de terminal) ---
  home-manager = {
    useGlobalPkgs        = true;
    useUserPackages      = true;
    backupFileExtension  = "backup";
    users.g4ng.imports   = [ ../../users/g4ng/dots/common.nix ];
  };

  system.stateVersion = "25.11";
}
