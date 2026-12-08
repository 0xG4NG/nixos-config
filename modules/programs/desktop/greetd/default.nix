{ config, pkgs, ... }:

# Login en modo texto con tuigreet: elige sesión (niri…) y recuerda usuario y
# última sesión. Sustituye a SDDM (sin temas que configurar).
{
  services.greetd = {
    enable = true;
    settings.default_session = {
      user    = "greeter";
      command = builtins.concatStringsSep " " [
        "${pkgs.tuigreet}/bin/tuigreet"
        "--time"
        "--asterisks"
        "--remember"
        "--remember-session"
        "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
      ];
    };
  };

  # Desbloquea gnome-keyring al iniciar sesión desde greetd.
  security.pam.services.greetd.enableGnomeKeyring = true;
}
