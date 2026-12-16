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
  # Japanese network egress; keep English messages but Japanese regional formats.
  time.timeZone = "Asia/Tokyo";
  i18n = {
    supportedLocales = [
      "C.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "en_GB.UTF-8/UTF-8"
      "ja_JP.UTF-8/UTF-8"
    ];
    extraLocaleSettings = {
      LC_TIME = lib.mkForce "ja_JP.UTF-8";
      LC_COLLATE = "ja_JP.UTF-8";
      LC_NUMERIC = "ja_JP.UTF-8";
      LC_MONETARY = lib.mkForce "ja_JP.UTF-8";
      LC_PAPER = "ja_JP.UTF-8";
      LC_NAME = "ja_JP.UTF-8";
      LC_ADDRESS = "ja_JP.UTF-8";
      LC_TELEPHONE = "ja_JP.UTF-8";
      LC_MEASUREMENT = "ja_JP.UTF-8";
      LC_IDENTIFICATION = "ja_JP.UTF-8";
    };
  };

  # Fixed Tokyo location for GeoClue consumers and Chrome's portal provider.
  services.geoclue2 = {
    enableStatic = true;
    staticLatitude = 35.6762;
    staticLongitude = 139.6503;
    staticAltitude = 0;
    staticAccuracy = 100;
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
