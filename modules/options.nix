{
  lib,
  myvars,
  ...
}:
with lib;
let
  cfg = config.mymodules;
in
{
  options.mymodules = {
    virtualization = {
      enable = mkOption {
        type = types.bool;
        default = cfg.virtualization.docker.enable || cfg.virtualization.qemu.enable;
        description = "Virtualization related";
      };
      docker.enable = mkEnableOption "Enable docker server";
      qemu.enable = mkEnableOption "QEMU KVM";
      microvm = {
        host.enable = mkEnableOption "Enable MicroVM Host";
        host.infras = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "VM Infrastructures on host";
        };
        guest.enable = mkEnableOption "Enable MicroVM Guest";
        guest.isInfra = (mkEnableOption "Current build is infra or not") // {
          default = true;
        };
      };
    };

    desktop = {
      enable = mkOption {
        type = types.bool;
        default = cfg.desktop.niri.enable;
        description = "Enable Desktop Environments";
      };
      animeboot.enable = mkEnableOption "Enable anime boot with grub theme and plymouth";
      niri.enable = mkEnableOption "Niri WM";
      game.enable = mkEnableOption "Games";
      keyremap.enable = mkEnableOption "Remap capslock and escape";
      fhs.enable = mkEnableOption "the `fhs` command (buildFHSEnv) for running non-NixOS binaries";
      wireshark.enable = mkEnableOption "wireshark (capture tools + setcap dumpcap)";
      vpn = {
        lab.enable = mkEnableOption "Lab VPN (OpenFortiVPN)";
        sjtu.enable = mkEnableOption "SJTU VPN (strongSwan)";
      };
      remote-desktop = {
        sunshine.enable = mkEnableOption "Enable sunshine remote desktop";
        rustdesk.enable = mkEnableOption "RustDesk remote desktop (unattended Wayland build, DRM/KMS capture)";
      };
    };

    security = {
      audit.enable = mkEnableOption ''
        the Linux audit trail (auditd) for login sessions: every command run as
        root, access to decrypted secrets and SSH host keys, and changes to SSH,
        account, PAM, Nix trust and audit configuration. Logs stay in
        /var/log/audit on the host (capped at 5 x 50 MiB)
      '';
    };

    server = {
      nezha-agent.enable = mkEnableOption "Enable nezha-monitor agent";
      nezha-server.enable = mkEnableOption "Enable nezha-monitor server";
      rustdesk-server.enable = mkEnableOption "Enable rustdesk server";
      rustdesk-console.enable = mkEnableOption "Enable RustDesk Console API and web frontend";
      duplicati.enable = mkEnableOption "Enable duplicati backup tool";
      kopia-server.enable = mkEnableOption "Enable duplicati backup tool";
      backrest.enable = mkEnableOption "Enable backrest (restic) backup tool";
      syncthing.enable = mkEnableOption "Enable syncthing server";
      vaultwarden.enable = mkEnableOption "Enable vaultwarden password manager";
      homepage-dashboard.enable = mkEnableOption "Enable homepage-dashboard";
      minio.enable = mkEnableOption "Enable minio s3 storage";
      openlist.enable = mkEnableOption "Enable OpenList file driver";
      openclaw.enable = mkEnableOption "Enable OpenClaw agent";
      openviking-server.enable = mkEnableOption "Enable OpenViking context database server";
      siyuan-server.enable = mkEnableOption "Enable siyuan server";
      hubproxy.enable = mkEnableOption "Enable hubproxy server";
      xpipe-webtop.enable = mkEnableOption "Enable xpipe webtop";
      sub2api.enable = mkEnableOption "Enable sub2api LLM api gateway";
      authentik.enable = mkEnableOption "Enable authentik server";
      sshwifty.enable = mkEnableOption "Enable sshwifty server";
      ncm-api.enable = mkEnableOption "Enable NeteaseCloudMusic API server";
      rustical.enable = mkEnableOption "Enable rustical (caldav) server";
      code-server.enable = mkEnableOption "Enable code-server";
      novnc-websockify = {
        enable = mkEnableOption "Enable websockify token-based WebSocket relay (for noVNC)";
        enableWeb = mkEnableOption "Serve the bundled noVNC web frontend at the websocket endpoint";
      };
      lab-cms.enable = mkEnableOption "Enable the lab website CMS";
      rhcg-site.enable = mkEnableOption "Enable the static site publisher";
      cloudreve = {
        master.enable = mkEnableOption "Enable cloudreve master";
      };
      immich = {
        machine-learning.enable = mkEnableOption "Enable immich machine-learning";
      };
      juicefs = {
        enable = mkEnableOption "Enable juicefs daemon";
        enableS3Gateway = mkEnableOption "Enable juicefs s3 gateway";
        enableWebdav = mkEnableOption "Enable juicefs webdav gateway";
        meta-url = mkOption {
          type = types.str;
          description = "Metadata url for juicefs";
        };
      };
      redis = {
        juicefs-meta = {
          enable = mkEnableOption "Enable juicefs meta redis database";
          port = mkOption {
            type = types.port;
            default = 6379;
          };
          isSlave = mkEnableOption "Whether the databse is slave";
        };
      };
      easytier = {
        enable = mkEnableOption "Enable easytier with web controller";
        config-server = mkOption {
          type = types.str;
          default = "${myvars.username}";
        };
      };
    };
  };
}
