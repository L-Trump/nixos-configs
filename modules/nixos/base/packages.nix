{
  pkgs,
  config,
  ...
}:
{
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # broadly useful on every host
    lsof # list open files
    psmisc # killall/pstree/prtstat/fuser/...
    ethtool
    pv # pipe view

    lm_sensors # `sensors` command
    pciutils # lspci
    usbutils # lsusb
    dmidecode # SMBIOS/DMI hardware info (from the BIOS)
    parted
    smartmontools # smartctl -a /dev/nvme0n1
    nvme-cli
    hdparm # for disk performance, command

    # System-wide interpreter
    python3

    # system monitoring
    strace # system call tracing
    sysstat
    iotop-c
    sysbench
    iftop
    htop
    bottom
    dux-gop # system & process monitoring TUI, replaces btop/nmon

    # system tools
    fuse
    fuse3
    nfs-utils
    nixos-firewall-tool # a tool that temporarily manage nixos firewall
    config.boot.kernelPackages.usbip
  ];

  programs.fish.enable = true;
}
