{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myhome.tuiExtra.pi.pi-web;
  homeDir = config.home.homeDirectory;

  # ==================== tweak here ====================

  # Port.
  port = 30141;

  # Listen address:
  #   "easytier.ltnet"  SDWAN-only (default, safest)
  #   "127.0.0.1"       local only, passwordless is fine
  #   "0.0.0.0"         all interfaces, requires passwordEnvFile
  listenHost = "0.0.0.0";

  # Password and Host allowlist live in an encrypted env file
  # (nixos-secrets: pi-web/pi-web.env.age, declared in secrets/home/pi-web.nix),
  # so hostnames stay out of the public repo:
  #   PI_WEB_PASSWORD=...
  #   PI_WEB_ALLOWED_HOSTS=host1,*.example.com
  # null = no password and no Host check (only for 127.0.0.1 / private networks).
  passwordEnvFile = config.age.secrets.pi-web-env.path;

  # Exit after this many ms idle; 0 = never. Upstream default is 600000 (10 min),
  # and Restart=on-failure won't revive a clean exit, so the service would just
  # disappear after ten minutes.
  idleTimeoutMs = 0;

  # ====================================================

  # pkgs.pi-web (overlay) ships the prebuilt .next bundled with the npm release,
  # so neither `next build` nor SWC downloads happen in the sandbox.
  piWeb = "${pkgs.pi-web}/bin/pi-web";

  piWebArgs = [
    piWeb
    "--port"
    (toString port)
    "--hostname"
    listenHost
    "--no-open"
  ];
in
{
  config = lib.mkIf cfg.enable {
    # Runs as the normal user: pi-web reads sessions and credentials from
    # ~/.pi/agent. Home-manager regenerates the unit on every boot, so
    # impermanence needs no extra whitelist entry. HM does not enable units by
    # itself (`Install.WantedBy or [ ]` in modules/systemd.nix), so hook it to
    # graphical-session.target explicitly.
    systemd.user.services.pi-web = {
      Unit = {
        Description = "pi-web (web UI for the pi coding agent)";
        # user manager has no network-online.target
        After = [ "network.target" ];
      };
      Service = {
        Type = "exec";
        Environment = [
          "HOME=${homeDir}"
          # the browser terminal spawns $SHELL (falls back to /bin/sh, absent on
          # NixOS); keep in sync with modules/nixos/base/user-group.nix
          "SHELL=${pkgs.fish}/bin/fish"
          "PATH=${homeDir}/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin:/etc/profiles/per-user/${config.home.username}/bin"
          # default is ~/.pi/agent; spelled out to not rely on inherited HOME
          "PI_CODING_AGENT_DIR=${homeDir}/.pi/agent"
          # never open a browser under systemd
          "PI_WEB_NO_OPEN=1"
          # version is pinned by Nix, no need to check upstream
          "PI_WEB_SKIP_VERSION_CHECK=1"
          "NEXT_TELEMETRY_DISABLED=1"
          "PI_WEB_IDLE_TIMEOUT_MS=${toString idleTimeoutMs}"
        ];
        ExecStart = lib.escapeShellArgs piWebArgs;
        WorkingDirectory = homeDir;
        Restart = "on-failure";
        RestartSec = "3s";
        # null = passwordless (127.0.0.1 / private network only)
        EnvironmentFile = lib.mkIf (passwordEnvFile != null) passwordEnvFile;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
