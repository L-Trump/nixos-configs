{
  config,
  pkgs,
  ...
}:
{
  # Auto-mount removable drives. Needs services.udisks2, which
  # modules/nixos/desktop/hardware.nix enables.
  services.udiskie.enable = true;

  systemd.user.targets.tray = {
    Unit = {
      Description = "Home Manager System Tray";
      Requires = [ "graphical-session-pre.target" ];
    };
  };

  home.packages = with pkgs; [
    networkmanagerapplet
    brightnessctl
    # screen recording
    wf-recorder # screen recording

    # virt-manager # manage the libvirt VMs
    # virt-viewer # vnc/spice console for the libvirt VMs
  ];
}
