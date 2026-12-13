# Extrae de cada nixosConfiguration lo que pinta el mapa (red, puertos,
# servicios, módulos misc.*, secretos…). Uso, desde la raíz del repo:
#
#   nix eval --impure --json --file infra-map/extract.nix > infra-map/nodes.json
#   python3 infra-map/build.py
#
# Cada campo va envuelto en `safe`: si un host no evalúa entero (p. ej. un
# secreto que falta), el resto de campos sale igual y ese queda en null.
let
  flake = builtins.getFlake (toString ./..);
  lib   = flake.inputs.nixpkgs.lib;

  safe = v:
    let r = builtins.tryEval (builtins.deepSeq v v);
    in if r.success then r.value else null;

  # Servicios NixOS que interesa ver en el mapa. Añade los tuyos.
  watched = [
    "openssh" "sunshine" "syncthing" "tor" "flatpak" "tailscale" "netbird"
    "nginx" "caddy" "traefik" "prometheus" "grafana" "uptime-kuma" "loki"
    "jellyfin" "immich" "vaultwarden" "home-assistant" "adguardhome" "blocky"
    "unbound" "kea" "postgresql" "greetd" "power-profiles-daemon"
    "udisks2" "enshrouded" "wireguard" "cloudflared" "samba" "nfs"
  ];

  misc = c: lib.attrNames (lib.filterAttrs
    (_: m: builtins.isAttrs m && (m.enable or false) == true) c.misc);

  host = name: sys:
    let c = sys.config; fw = c.networking.firewall; in {
      hostName     = safe c.networking.hostName;
      stateVersion = safe c.system.stateVersion;
      interfaces   = safe (lib.mapAttrs
        (_: i: map (a: "${a.address}/${toString a.prefixLength}") i.ipv4.addresses)
        (lib.filterAttrs (_: i: i.ipv4.addresses != [ ]) c.networking.interfaces));
      networkmanager = safe c.networking.networkmanager.enable;
      nmProfiles   = safe (lib.mapAttrs (_: p: (p.ipv4 or { }).addresses or null)
        c.networking.networkmanager.ensureProfiles.profiles);
      gateway      = safe (if c.networking.defaultGateway == null then null
                           else c.networking.defaultGateway.address);
      nameservers  = safe c.networking.nameservers;
      firewall = safe {
        enable    = fw.enable;
        tcp       = fw.allowedTCPPorts;
        udp       = fw.allowedUDPPorts;
        tcpRanges = map (r: "${toString r.from}-${toString r.to}") fw.allowedTCPPortRanges;
        udpRanges = map (r: "${toString r.from}-${toString r.to}") fw.allowedUDPPortRanges;
      };
      # Solo opciones `enable` reales: las renombradas (visible = false) hacen
      # `abort` al leerlas, y eso tryEval no lo captura.
      services = builtins.filter (s:
        let o = (sys.options.services.${s} or { }).enable or null; in
        o != null && (o.visible or true) != false
        && safe c.services.${s}.enable == true) watched;
      misc = safe (misc c);
      virtualisation = safe (lib.filterAttrs (_: v: v) {
        podman   = c.virtualisation.podman.enable;
        docker   = c.virtualisation.docker.enable;
        libvirtd = c.virtualisation.libvirtd.enable;
      });
      containers = safe (lib.attrNames c.virtualisation.oci-containers.containers);
      secrets    = safe (lib.attrNames c.age.secrets);
      users      = safe (lib.attrNames (lib.filterAttrs (_: u: u.isNormalUser) c.users.users));
      desktop    = safe (lib.filterAttrs (_: v: v) {
        niri   = c.programs.niri.enable or false;
        plasma = c.services.desktopManager.plasma6.enable or false;
        sddm   = c.services.displayManager.sddm.enable or false;
      });
    };
in
lib.mapAttrs host flake.nixosConfigurations
