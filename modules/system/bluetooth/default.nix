{ config, lib, ... }:

let
  cfg = config.misc.bluetooth;
in
{
  # La interfaz gráfica es Bluedevil, que viene con KDE.
  options.misc.bluetooth.enable = lib.mkEnableOption "Bluetooth (bluez)";

  config = lib.mkIf cfg.enable {
    hardware.bluetooth.enable      = true;
    hardware.bluetooth.powerOnBoot = true;
  };
}
