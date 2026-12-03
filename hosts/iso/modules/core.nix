# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  lib,
  myvars,
  inputs,
  ...
}:
{
  networking.hostName = "iso"; # Define your hostname.

  image.modules.iso = {
    isoImage.makeEfiBootable = true; # boot from efi
    isoImage.makeUsbBootable = true; # add isohybrid MBR，bootable with dd to usb disk
  };

  # shrink iso size
  services.speechd.enable = false;
  environment.etc."nix/inputs/nixpkgs".enable = false;
  nix.registry.nixpkgs.flake = lib.mkForce null;
  # registry point to online specefic commit
  nix.registry.nixpkgs.to = lib.mkForce {
    type = "github";
    owner = "NixOS";
    repo = "nixpkgs";
    rev = inputs.nixpkgs.rev;
  };
  nix.nixPath = lib.mkOverride 10 [ ];
  nix.settings.nix-path = lib.mkOverride 10 "nixpkgs=flake:nixpkgs";
  home-manager.users.${myvars.username} = {
    programs.mpv.enable = lib.mkForce false;
    nix.registry = lib.mkForce { };
  };

  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;
  services.libinput.touchpad = {
    naturalScrolling = true;
    clickMethod = "clickfinger";
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.11"; # Did you read the comment?
}
