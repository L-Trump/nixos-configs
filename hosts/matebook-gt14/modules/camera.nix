{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Set to false to fall back to libcamera SoftISP if PSYS affects suspend.
  useHardwareIsp = true;
  kernelPackages = config.boot.kernelPackages;
  hal = pkgs.callPackage ../camera/ipu6-hal.nix { };
  icamerasrc = pkgs.gst_all_1.icamerasrc-ipu6epmtl.override {
    ipu6-camera-hal = hal;
  };
  videoDeviceNumber = 60;
  relayName = "gc2607";
in
{
  # Keep the mainline ISYS and the existing bridge/sensor modules. Do not
  # enable the stock NixOS IPU6 integration, which installs extra drivers.
  boot.extraModulePackages = [
    (kernelPackages.callPackage ../camera/gc2607-kernel.nix { })
  ]
  ++ lib.optional useHardwareIsp (kernelPackages.callPackage ../camera/ipu6-psys.nix { });

  boot.kernelModules = lib.optional useHardwareIsp "intel_ipu6_psys";

  environment.systemPackages = with pkgs; [
    v4l-utils
    libcamera
  ];

  nixpkgs.overlays = lib.optional (!useHardwareIsp) (
    final: prev: {
      libcamera = prev.callPackage ../camera/libcamera.nix { libcamera = prev.libcamera; };
    }
  );

  # Only expose the processed camera to applications. The system relay owns
  # the raw media graph, while the normal desktop camera portal remains usable.
  services.udev.extraRules = lib.mkIf useHardwareIsp ''
    SUBSYSTEM=="intel-ipu6-psys", MODE="0600", GROUP="root"
    SUBSYSTEM=="media", DRIVERS=="intel-ipu6", MODE="0600", GROUP="root", TAG-="uaccess"
    SUBSYSTEM=="video4linux", DRIVERS=="intel-ipu6", MODE="0600", GROUP="root", TAG-="uaccess"
  '';

  systemd.tmpfiles.rules = lib.optional useHardwareIsp "d /run/camera 0755 root root -";

  services.pipewire.wireplumber.extraConfig."gc2607-hardware-isp" = lib.mkIf useHardwareIsp {
    "monitor.libcamera.rules" = [
      {
        matches = [ { "device.description" = "gc2607"; } ];
        actions.update-props."device.disabled" = true;
      }
    ];
    "monitor.v4l2.rules" = [
      {
        matches = [ { "device.product.name" = "ipu6"; } ];
        actions.update-props."device.disabled" = true;
      }
    ];
  };

  services.v4l2-relayd.instances.${relayName} = lib.mkIf useHardwareIsp {
    enable = true;
    cardLabel = "GC2607 Camera";
    extraPackages = [ icamerasrc ];
    input = {
      pipeline = "icamerasrc device-name=gc2607-uf";
      format = "NV12";
      width = 1920;
      height = 1080;
      framerate = 30;
    };
  };

  systemd.services."v4l2-relayd-${relayName}" = lib.mkIf useHardwareIsp {
    after = [ "systemd-modules-load.service" ];
    preStart = lib.mkForce ''
      mkdir -p "$(dirname "$V4L2_DEVICE_FILE")"
      ${kernelPackages.v4l2loopback.bin}/bin/v4l2loopback-ctl \
        add --name "GC2607 Camera" --exclusive-caps=1 --buffers=8 \
        ${toString videoDeviceNumber} || [ $? -eq 17 ]
      echo /dev/video${toString videoDeviceNumber} > "$V4L2_DEVICE_FILE"
    '';
    # Keep the stable device number across the normal idle relay restarts.
    postStop = lib.mkForce ''
      rm -f "$V4L2_DEVICE_FILE"
    '';
  };
}
