{
  mysecrets,
  config,
  lib,
  ...
}:
{
  age.secrets = lib.mkIf config.mymodules.server.rustdesk-server.enable {
    # EnvironmentFile is read by systemd, not directly by the service user.
    rustdesk-management-env = {
      file = "${mysecrets}/rustdesk-server/management.env.age";
      mode = "0400";
    };
    rustdesk-private-key = {
      file = "${mysecrets}/rustdesk-server/private.key.age";
      owner = "rustdesk";
      group = "rustdesk";
      mode = "0400";
    };
  };
}
