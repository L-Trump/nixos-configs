{
  pkgs,
  config,
  lib,
  ...
}:
let
  cfg = config.mymodules.desktop.vpn;
in
{
  imports = [ ./swanctl.nix ];

  config = lib.mkMerge [
    (lib.mkIf cfg.lab.enable {
      environment.systemPackages = [
        pkgs.openfortivpn
        (pkgs.writeScriptBin "lab-vpn" (builtins.readFile ./scripts/lab-vpn))
      ];
    })
    (lib.mkIf cfg.sjtu.enable {
      environment.systemPackages = [
        (pkgs.writeScriptBin "sjtu-vpn" (builtins.readFile ./scripts/sjtu-vpn))
      ];
      environment.etc."ipsec.d/cacerts/isrgrootx1.pem".source = ./certs/isrgrootx1.pem;
      environment.etc."ipsec.d/cacerts/addtrust.pem".source = ./certs/addtrust.pem;
      environment.etc."ipsec.d/cacerts/DigiCertGlobalRootG3.crt.pem".source =
        ./certs/DigiCertGlobalRootG3.crt.pem;
    })
  ];
}
