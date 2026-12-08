{ config, lib, pkgs, ... }:

let
  cfg = config.misc.desktop-base;
in
{
  options.misc.desktop-base = {
    enable = lib.mkEnableOption "Base de escritorio Wayland (xdg.portal + gnome-keyring)";

    gnomeKeyring = lib.mkOption {
      type        = lib.types.bool;
      default     = true;
      description = "Activa gnome-keyring y su integración PAM con SDDM.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.portal = {
      enable       = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.kdePackages.xdg-desktop-portal-kde ];
      config = {
        # En sesión KDE, el portal KDE gestiona todo (incluido ScreenCast/screen share).
        # xdg-desktop-portal-kde viene incluido automáticamente por services.desktopManager.plasma6.
        KDE = {
          default = [ "kde" ];
        };
        # En niri, ScreenCast/Screenshot van por el portal gnome (lo añade programs.niri).
        niri = {
          default = [ "gnome" "gtk" ];
        };
        common = {
          default = [ "gtk" ];
        };
      };
    };

    environment.systemPackages = [ pkgs.xdg-utils ];

    # Activa el backend Wayland nativo en apps Electron (Vesktop, VSCode, etc.)
    # necesario para que el screen sharing use el portal PipeWire en lugar de X11.
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    services.gnome.gnome-keyring.enable           = lib.mkIf cfg.gnomeKeyring true;
    security.pam.services.sddm.enableGnomeKeyring = lib.mkIf cfg.gnomeKeyring true;
  };
}
