{ ... }:
{
  mymodules = {
    virtualization = {
      enable = false;
      docker.enable = false;
      qemu.enable = false;
      microvm = {
        host.enable = false;
        guest.enable = false;
        guest.isInfra = false;
      };
    };
    desktop = {
      enable = false;
      animeboot.enable = false;
      niri.enable = false;
      game.enable = false;
      keyremap.enable = false;
      fhs.enable = false;
      wireshark.enable = false;
      vpn.lab.enable = false;
      vpn.sjtu.enable = false;
      remote-desktop.sunshine.enable = false;
      remote-desktop.rustdesk.enable = false;
    };
    security = {
      audit.enable = false;
    };

    server = {
      easytier.enable = false;
      nezha-agent.enable = false;
      nezha-server.enable = false;
      rustdesk-server.enable = false;
      rustdesk-console.enable = false;
      duplicati.enable = false;
      kopia-server.enable = false;
      backrest.enable = false;
      syncthing.enable = false;
      hubproxy.enable = false;
      vaultwarden.enable = false;
      homepage-dashboard.enable = false;
      minio.enable = false;
      openlist.enable = false;
      siyuan-server.enable = false;
      xpipe-webtop.enable = false;
      sub2api.enable = false;
      authentik.enable = false;
      sshwifty.enable = false;
      ncm-api.enable = false;
      rustical.enable = false;
      code-server.enable = false;
      novnc-websockify = {
        enable = false;
        enableWeb = false;
      };
      lab-cms.enable = false;
      rhcg-site.enable = false;
      immich.machine-learning.enable = false;
      juicefs = {
        enable = false;
        enableS3Gateway = false;
        enableWebdav = false;
      };
      openclaw.enable = false;
      openviking-server.enable = false;
      redis = {
        juicefs-meta = {
          enable = false;
          isSlave = false;
        };
      };
      cloudreve = {
        master.enable = false;
      };
    };
  };

  myhome = {
    tuiExtra = {
      enable = false;
      mail.enable = false;
      lsp.enable = false;
      openclaw.enable = false;
      agy-cli.enable = false;
      pi = {
        enable = false;
        pi-web.enable = false;
      };
      tuios.enable = false;
      # lsp.lang = ["all"];
    };
    desktop = {
      enable = false;
      niri.enable = false;
      daily.enable = false;
      daily.game.enable = false;
    };
  };
}
