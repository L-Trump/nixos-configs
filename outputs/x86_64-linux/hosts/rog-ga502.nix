{
  # NOTE: the args not used in this file CAN NOT be removed!
  # because haumea pass argument lazily,
  # and these arguments are used in the functions like `mylib.nixosSystem`, `mylib.colmenaSystem`, etc.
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
  name = "rog-ga502";
  tags = [ name ];
  ssh-user = "root";

  preset = mypresets.daily;
  myconfigs.mymodules = lib.recursiveUpdate preset.mymodules {
    server = {
      juicefs.enable = true;
      kopia-server.enable = false;
      backrest.enable = true;
      openlist.enable = true;
      nezha-agent.enable = true;
      openclaw.enable = false;
      openviking-server.enable = false;
      sub2api.enable = false;
    };
  };
  myconfigs.myhome = lib.recursiveUpdate preset.myhome {
    tuiExtra = {
      openclaw.enable = false;
      pi.pi-web.enable = true;
    };
  };
  modules = {
    nixos-modules = map mylib.relativeToRoot [
      # common
      "secrets/modules"
      "modules/nixos/default.nix"
      # host specific
      "hosts/${name}/modules"
    ];
    home-modules = map mylib.relativeToRoot [
      # common
      "home/default.nix"
      "secrets/home"
      # host specific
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
