{ config, lib, pkgs, ... }:

# Escritorio KDE Plasma 6 con SDDM. Lo mínimo declarado: tema, fuentes, fondo,
# atajos y ajustes de apps se configuran desde la interfaz (Ajustes del sistema).
let
  cfg = config.misc.desktop;
in
{
  options.misc.desktop.enable =
    lib.mkEnableOption "Escritorio KDE Plasma 6 + SDDM + Flatpak";

  config = lib.mkIf cfg.enable {
    services.desktopManager.plasma6.enable = true;

    services.displayManager.sddm = {
      enable         = true;
      wayland.enable = true;
    };

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa
      khelpcenter
    ];

    # Discover puede instalar apps desde Flathub.
    services.flatpak.enable = true;

    programs.firefox.enable = true;

    environment.systemPackages = with pkgs; [
      ghostty
      xdg-utils
    ];

    # Backend Wayland nativo en apps Electron (Vesktop, Obsidian…).
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
