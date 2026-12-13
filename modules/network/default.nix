{ hostName, lib, ... }:

let
  dns = [ "8.8.8.8" "8.8.4.4" ];

  # Todos los hosts usan NetworkManager. Con `address`, se crea un perfil
  # ethernet con IP fija; sin él, DHCP.
  profiles = {
    toledo = {
      address = "192.168.1.101";
      gateway = "192.168.1.1";
    };
    laptop = { };
  };

  p       = profiles.${hostName};
  hasAddr = p ? address;

  hostsMap = lib.mapAttrs'
    (name: cfg: lib.nameValuePair cfg.address [ name "${name}.lan" ])
    (lib.filterAttrs (_: cfg: cfg ? address) profiles);
in
{
  networking.hostName        = hostName;
  networking.hosts           = hostsMap;
  networking.firewall.enable = true;
  services.timesyncd.enable  = true;

  networking.networkmanager = {
    enable            = true;
    insertNameservers = dns;

    ensureProfiles.profiles = lib.mkIf hasAddr {
      "static-eth" = {
        connection = { id = "static-eth"; type = "ethernet"; };
        ipv4 = {
          method    = "manual";
          addresses = "${p.address}/24";
          gateway   = p.gateway;
          dns       = lib.concatStringsSep "," dns;
        };
        ipv6.method = "ignore";
      };
    };
  };
}
