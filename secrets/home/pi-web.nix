{
  lib,
  config,
  inputs,
  ...
}:
let
  inherit (inputs) mysecrets;

  cfg = config.myhome.tuiExtra.pi.pi-web;
in
{
  config = lib.mkIf cfg.enable {
    age.secrets.pi-web-env = {
      file = "${mysecrets}/pi-web/pi-web.env.age";
      path = "${config.home.homeDirectory}/.pi/pi-web.env";
    };
  };
}
