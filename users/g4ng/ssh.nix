{ osConfig, lib, ... }:

{
  programs.ssh = {
    enable = true;
    # Solo en los hosts que tienen el secreto github_ssh (de momento, laptop).
    matchBlocks = lib.mkIf (osConfig.age.secrets ? github_ssh) {
      "github.com" = {
        hostname     = "github.com";
        user         = "git";
        identityFile = osConfig.age.secrets.github_ssh.path;
      };
    };
  };
}
