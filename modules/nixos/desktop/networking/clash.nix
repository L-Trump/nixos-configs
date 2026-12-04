{ pkgs, ... }:
{
  # Clash
  programs.clash-verge = {
    enable = true;
    autoStart = false;
    package = pkgs.clash-verge-rev;
    serviceMode = true;
    tunMode = true;
  };
  # Mihomo's local TUN can reinject packets that conntrack sees as invalid.
  networking.firewall.trustedInterfaces = [ "Meta" ];
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 7890;
      to = 7895;
    }
  ];
}
