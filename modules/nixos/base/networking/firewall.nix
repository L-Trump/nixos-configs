{
  lib,
  ...
}:
{
  # Use nftables as the backend (no iptables compatibility layer).
  networking.nftables.enable = true;

  # Posture: the firewall is off by default and each host opts in with
  # `firewall.enable = true` - currently only the cloud VMs that sit directly on
  # the public internet do so, see hosts/*/modules/core.nix.
  #
  # This deliberately keeps per-service `openFirewall` port registration working
  # instead of mkForce-ing allowedTCPPorts/allowedUDPPorts to an empty list: the
  # cost is that the port inventory is spread across modules, the benefit is that
  # adding a service needs no edit to one central whitelist.
  networking.firewall.enable = lib.mkDefault false;
}
