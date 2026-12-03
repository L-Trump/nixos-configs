{ config, pkgs, ... }:
{
  # The IPU6 ISYS driver and firmware are already provided by the kernel.
  # Keep the legacy out-of-tree IPU6 stack disabled as in the suspend workaround.
  boot.extraModulePackages = [
    (config.boot.kernelPackages.callPackage ../camera/gc2607-kernel.nix { })
  ];

  environment.systemPackages = with pkgs; [
    v4l-utils
    libcamera
  ];
}
