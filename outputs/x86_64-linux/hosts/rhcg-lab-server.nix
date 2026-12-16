{
  inputs,
  lib,
  myvars,
  mypresets,
  mylib,
  system,
  genSpecialArgs,
  ...
}@args:
let
  name = "rhcg-lab-server";
  tags = [ name ];
  ssh-user = "root";

  preset = mypresets.server;
  myconfigs.mymodules = lib.recursiveUpdate preset.mymodules {
    virtualization.qemu.enable = true;
    server.sub2api.enable = true;
    desktop = {
      enable = true;
      niri.enable = true;
      fhs.enable = true;
      vpn.lab.enable = true;
      remote-desktop = {
        sunshine.enable = true;
        rustdesk.enable = true;
      };
    };
  };
  myconfigs.myhome = lib.recursiveUpdate preset.myhome {
    tuiExtra = {
      enable = true;
      pi = {
        enable = true;
        pi-web.enable = true;
      };
      lsp = {
        enable = true;
        lang = [ "all" ];
      };
      tuios.enable = true;
    };
    desktop = {
      enable = true;
      niri.enable = true;
      daily.enable = false;
    };
  };
  modules = {
    nixos-modules = map mylib.relativeToRoot [
      "secrets/modules"
      "modules/nixos/default.nix"
      "hosts/${name}/modules"
    ];
    home-modules = map mylib.relativeToRoot [
      "home/default.nix"
      "secrets/home"
      "hosts/${name}/home"
    ];
  };
  systemArgs = modules // args // myconfigs;
in
{
  nixosConfigurations."${name}" = mylib.nixosSystem systemArgs;
  colmena."${name}" = mylib.colmenaSystem (systemArgs // { inherit tags ssh-user; });
  colmenaMeta = {
    nodeNixpkgs."${name}" = import inputs.nixpkgs {
      inherit system;
      config = myvars.nixpkgs-config;
    };
    nodeSpecialArgs."${name}" = { inherit (myconfigs) mymodules; };
  };
}
