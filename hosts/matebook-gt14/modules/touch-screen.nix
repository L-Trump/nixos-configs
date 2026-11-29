# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Reload i2c-hid to power-cycle the touchscreen, retrying up to 3 times:
  # an occasional all-zero descriptor read makes probe fail with -22 and the
  # kernel drops the device.
  reloadI2cHid = pkgs.writeShellScript "reload-i2c-hid" ''
    for i in 1 2 3; do
      ${pkgs.kmod}/bin/modprobe -r i2c_hid_acpi
      sleep 1
      ${pkgs.kmod}/bin/modprobe i2c_hid_acpi
      if grep -q FTSC1000 /proc/bus/input/devices &&
        grep -q SP1520T /proc/bus/input/devices; then
        echo "i2c-hid reloaded ok (attempt $i)"
        exit 0
      fi
      echo "attempt $i: touch devices missing, retrying" >&2
    done
    echo "i2c-hid reload failed after 3 attempts" >&2
    exit 1
  '';
in
{
  systemd.services.touchscreen-workaround = {
    description = "Workaround for i2c-hid-based touchscreen";
    after = [
      "systemd-user-sessions.service"
      "getty@tty1.service"
      "systemd-logind.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      # Without RemainAfterExit this oneshot goes dead after each run, so every
      # `nixos-rebuild switch` re-runs it when multi-user.target is re-activated
      # (2026-11-28 02:06:35: that killed the probe and the devices vanished for 78s).
      RemainAfterExit = true;
      ExecStart = "${reloadI2cHid}";
    };
    wantedBy = [ "multi-user.target" ];
  };

  hardware.opentabletdriver.enable = true;

  # systemd.services.touchegg = {
  #   description = "Touchegg Daemon";
  #   after = [ "touchscreen-workaround.service" ];
  #   serviceConfig = {
  #     Type = "simple";
  #     ExecStart = "${pkgs.touchegg}/bin/touchegg --daemon";
  #     Restart = "on-failure";
  #   };
  #   wantedBy = [ "multi-user.target" ];
  # };
  #
  # environment.systemPackages = [ pkgs.touchegg ];
}
