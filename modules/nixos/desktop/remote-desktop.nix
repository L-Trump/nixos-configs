{
  config,
  lib,
  myvars,
  pkgs,
  ...
}:
let
  cfg = config.mymodules.desktop.remote-desktop;
  rustdesk = pkgs.rustdesk-unattended-wayland;

  gstPluginPath = rustdesk.passthru.gstPluginPath or "";
in
{
  services.sunshine = lib.mkIf cfg.sunshine.enable {
    enable = true;
    openFirewall = true;
    capSysAdmin = true;
  };

  # Sunshine runs as a user service, and a session without a seat (headless
  # streaming, locked screen) does not get logind's ACL on /dev/dri. Grant the
  # render group outright so capture keeps working there.
  users.users."${myvars.username}".extraGroups = lib.mkIf cfg.sunshine.enable [ "render" ];

  # Without an output there is nothing to capture, and the service otherwise
  # comes up before the compositor has one.
  systemd.user.services.sunshine = lib.mkIf cfg.sunshine.enable {
    after = [ "niri.service" ];
    preStart = ''
      for _ in {1..20}; do
        if ${config.programs.niri.package}/bin/niri msg outputs | ${pkgs.gnugrep}/bin/grep -q '^Output '; then
          exit 0
        fi
        sleep 0.5
      done

      echo "Sunshine requires at least one Niri output" >&2
      exit 1
    '';
  };

  environment.systemPackages = lib.mkIf cfg.rustdesk.enable [ rustdesk ];

  systemd.tmpfiles.rules = lib.mkIf cfg.rustdesk.enable [
    "d /usr/lib/rustdesk 0755 root root -"
    "L+ /usr/lib/rustdesk/libdrmtap.so.0 - - - - ${pkgs.libdrmtap}/lib/libdrmtap.so.0"
  ];

  systemd.services.rustdesk = lib.mkIf cfg.rustdesk.enable {
    description = "RustDesk remote desktop service";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [
      "network-online.target"
      "systemd-user-sessions.service"
      "display-manager.service"
    ];

    path = [
      "/run/wrappers"
      pkgs.procps
    ];

    environment = {
      PULSE_LATENCY_MSEC = "60";
      PIPEWIRE_LATENCY = "1024/48000";
    }
    // lib.optionalAttrs (gstPluginPath != "") {
      GST_PLUGIN_SYSTEM_PATH_1_0 = gstPluginPath;
    };

    serviceConfig = {
      ExecStart = "${rustdesk}/bin/rustdesk --service";
      Restart = "always";
      RestartSec = 2;
      KillMode = "mixed";
      TimeoutStopSec = 30;
      LimitNOFILE = 100000;
    };
  };
}
