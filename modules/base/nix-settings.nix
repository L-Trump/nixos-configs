{
  myvars,
  lib,
  pkgs,
  nixpkgs,
  ...
}:
{
  # auto upgrade nix to the unstable version
  # https://github.com/NixOS/nixpkgs/blob/nixos-unstable/pkgs/tools/package-management/nix/default.nix#L284
  nix.package = pkgs.nixVersions.latest;

  nix.settings = {
    # mkBefore keeps nixpkgs' default (https://cache.nixos.org/) at the end and
    # only puts these in front of it; a bare list would replace the default.
    substituters = lib.mkBefore [
      # Priority of the official substititer is 40
      # See https://cache.nixos.org/nix-cache-info
      # "https://mirrors.ustc.edu.cn/nix-channels/store?priority=37"
      "https://mirror.sjtu.edu.cn/nix-channels/store?priority=37"
      "https://nix-community.cachix.org"
      "https://nixpkgs-update-cache.nixos.org"
      "https://pi.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixpkgs-update-cache.nixos.org-1:U8d6wiQecHUPJFSqHN9GSSmNkmdiFW7GW7WNAnHW0SM="
      "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
    ];
    trusted-users = [ myvars.username ];
    builders-use-substitutes = true;
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # Save storage
  nix.settings.auto-optimise-store = true;

  # make `nix run nixpkgs#nixpkgs` use the same nixpkgs as the one used by this flake.
  nix.registry.nixpkgs.flake = nixpkgs;
}
