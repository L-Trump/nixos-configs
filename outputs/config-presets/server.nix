{ lib, ... }:
let
  bare = import ./bare.nix { inherit lib; };
in
lib.recursiveUpdate bare {
  mymodules = {
    # Forensics for privileged work on hosts that are reached over SSH; stays off
    # on desktops, where the GUI session would flood the access-denied key.
    security.audit.enable = true;
    virtualization = {
      enable = true;
      docker.enable = true;
    };
    server = {
      nezha-agent.enable = true;
      easytier.enable = true;
    };
  };
}
