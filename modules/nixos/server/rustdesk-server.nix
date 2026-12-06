{
  pkgs,
  mysecrets,
  config,
  lib,
  ...
}:
let
  cfg = config.mymodules.server.rustdesk-server;
  serverPkg = pkgs.rustdesk-server-databk;
  inherit (import "${mysecrets}/rustdesk-server/config.nix") relayHosts publicKey;
  privateKey = config.age.secrets.rustdesk-private-key;
  managementEnv = config.age.secrets.rustdesk-management-env;
  managementPort = 21120;
  managementDir = "/var/lib/rustdesk/management";
  managedService = {
    after = [ "agenix-chown.service" ];
    restartTriggers = [
      (builtins.hashFile "sha256" privateKey.file)
      (builtins.hashFile "sha256" managementEnv.file)
    ];
    environment.HOME = "/var/lib/rustdesk";
    serviceConfig = {
      # Both processes see the repository's keypair at RustDesk's native paths.
      BindReadOnlyPaths = [
        "${privateKey.path}:/var/lib/rustdesk/id_ed25519"
        "${pkgs.writeText "rustdesk-public-key" publicKey}:/var/lib/rustdesk/id_ed25519.pub"
      ];
      EnvironmentFile = managementEnv.path;
      Restart = "always";
      RestartSec = "3s";
    };
  };
in
{
  config = lib.mkIf cfg.enable {
    services.rustdesk-server = {
      enable = true;
      package = serverPkg;
      signal = {
        enable = true;
        inherit relayHosts;
        extraArgs = [
          "-k"
          "_"
        ];
      };
      relay.enable = true;
      openFirewall = true;
    };

    assertions = [
      {
        assertion = builtins.length relayHosts == 1 && builtins.head relayHosts != "";
        message = "Managed RustDesk on this host requires one advertised local relay address.";
      }
    ];

    systemd.services.rustdesk-signal = lib.mkMerge [
      managedService
      {
        environment = {
          RD_MANAGEMENT_BIND = "127.0.0.1:${toString managementPort}";
          RD_MANAGEMENT_DIR = managementDir;
        };
      }
    ];
    systemd.services.rustdesk-relay = lib.mkMerge [
      managedService
      {
        after = [ "rustdesk-signal.service" ];
        environment = {
          RD_HBBS_API_URL = "ws://127.0.0.1:${toString managementPort}/v1/control";
          RD_RELAY_ID = "relay-1";
          RD_RELAY_ADDRESS = builtins.head relayHosts;
        };
      }
    ];
  };
}
