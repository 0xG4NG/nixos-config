{ pkgs, ... }:

let
  # Paleta fija (antes venía de stylix).
  c = {
    base08 = "#F38BA8"; base09 = "#FAB387"; base0A = "#F9E2AF";
    base0B = "#A6E3A1"; base0D = "#89B4FA"; base0E = "#CBA6F7";
  };
in
{
  home.packages = [ pkgs.fastfetch ];

  xdg.configFile."fastfetch/config.jsonc".text = builtins.toJSON {
    "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";

    logo = {
      type = "builtin";
      source = "nixos";
      color = {
        "1" = c.base0E;
        "2" = c.base0D;
        "3" = c.base0B;
        "4" = c.base0A;
        "5" = c.base09;
        "6" = c.base08;
      };
    };

    modules = [
      "title"
      "separator"
      "os"
      "kernel"
      "uptime"
      "packages"
      "shell"
      "terminal"
      "wm"
      "display"
      "separator"
      "cpu"
      "gpu"
      "memory"
      "disk"
      "separator"
      "colors"
    ];
  };
}
