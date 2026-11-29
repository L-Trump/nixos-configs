{
  inputs,
  myvars,
  lib,
  nixpkgs,
  ...
}:
{
  imports = [
    # XDDXDD cache substituter
    # inputs.nur-xddxdd.nixosModules.nix-cache-attic
    inputs.nix-index-database.nixosModules.nix-index
  ];

  nixpkgs.config = myvars.nixpkgs-config;

  nix.gc = {
    automatic = lib.mkDefault true;
    dates = lib.mkDefault "weekly";
    options = lib.mkDefault "--delete-older-than 7d";
  };

  systemd.services.nix-gc.serviceConfig.Restart = "on-failure";

  # Builds cut off by a crash or power loss stay in the build dir (/nix/var/nix/builds,
  # Nix's default `build-dir`) on the persistent pool. Clear it at boot, before
  # nix-daemon runs; the line is boot-only, so Nix's own 7-day tmpfiles rule still
  # ages the directory at runtime.
  systemd.tmpfiles.rules = [ "D! /nix/var/nix/builds 0755 root root -" ];

  environment.etc."nix/inputs/nixpkgs".source = "${nixpkgs}";
  # make `nix repl '<nixpkgs>'` use the same nixpkgs as the one used by this flake.
  # discard all the default paths, and only use the one from this flake.
  nix.nixPath = lib.mkForce [ "/etc/nix/inputs" ];
  # https://github.com/NixOS/nix/issues/9574
  nix.settings.nix-path = lib.mkForce "nixpkgs=/etc/nix/inputs/nixpkgs";

  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;

  nix.channel.enable = false; # remove nix-channel related tools & configs, we use flakes instead.
}
