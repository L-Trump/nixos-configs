{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mymodules.server.rustdesk-console;
  package = pkgs.rustdesk-console;
  user = "rustdesk-console";
  stateDir = "/var/lib/${user}";
  backendPort = 21124;
  webPort = 21114;
in
{
  config = lib.mkIf cfg.enable {
    users.users.${user} = {
      isSystemUser = true;
      group = user;
    };
    users.groups.${user} = { };

    # Keep the existing API endpoint and port; the backend is loopback-only.
    networking.firewall.allowedTCPPorts = [ webPort ];

    systemd.services.rustdesk-console = {
      description = "RustDesk Console API";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      environment = {
        HOST = "127.0.0.1";
        PORT = toString backendPort;
        NODE_ENV = "production";
        DATA_DIR = stateDir;
        DB_TYPE = "sqlite";
        TRUSTED_PROXY = "true";
      };
      script = ''
        umask 077
        # Generate secrets once at runtime, not in the world-readable Nix store.
        if [ ! -s ${stateDir}/runtime.env ]; then
          tmp=$(${pkgs.coreutils}/bin/mktemp ${stateDir}/runtime.env.XXXXXX)
          printf 'JWT_SECRET=%s\nADMIN_PASSWORD=%s\n' \
            "$(${pkgs.openssl}/bin/openssl rand -hex 48)" \
            "$(${pkgs.openssl}/bin/openssl rand -hex 24)" > "$tmp"
          ${pkgs.coreutils}/bin/mv "$tmp" ${stateDir}/runtime.env
        fi
        set -a
        . ${stateDir}/runtime.env
        set +a
        ${package}/bin/rustdesk-console migrate
        exec ${package}/bin/rustdesk-console
      '';
      serviceConfig = {
        User = user;
        Group = user;
        WorkingDirectory = stateDir;
        StateDirectory = user;
        StateDirectoryMode = "0700";
        UMask = "0077";
        Restart = "on-failure";
        RestartSec = "3s";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
      };
    };

    systemd.services.rustdesk-console-web = {
      description = "RustDesk Console web frontend";
      wantedBy = [ "multi-user.target" ];
      after = [ "rustdesk-console.service" ];
      requires = [ "rustdesk-console.service" ];
      environment = {
        PORT = toString webPort;
        BIND_ADDR = "0.0.0.0";
        BACKEND_URL = "http://127.0.0.1:${toString backendPort}";
      };
      serviceConfig = {
        User = user;
        Group = user;
        ExecStart = "${package}/bin/rustdesk-console-web";
        Restart = "on-failure";
        RestartSec = "3s";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
      };
    };
  };
}
