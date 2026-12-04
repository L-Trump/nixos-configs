{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.nixos-hardware.nixosModules.common-cpu-intel
    inputs.nixos-hardware.nixosModules.common-pc-ssd
  ];

  networking = {
    hostName = "rhcg-lab-server";
    domain = "localdomain";
    networkmanager.enable = true;
    firewall.enable = true;
  };
  services.resolved.enable = true;
  services.libinput.enable = true;
  services.xserver.videoDrivers = [ "modesetting" ];

  # Alder Lake UHD 730; the live installation used i915 successfully.
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  hardware.graphics.extraPackages = with pkgs; [
    intel-compute-runtime
    intel-media-driver
    vpl-gpu-rt
  ];
  hardware.enableRedistributableFirmware = true;

  # First installation on this host.
  system.stateVersion = "26.11";
}
