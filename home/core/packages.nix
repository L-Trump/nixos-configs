{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    # nix related
    #
    # it provides the command `nom` works just like `nix
    # with more details log output
    nix-output-monitor
    nh # modern helper utility for Nix CLI
    # nix-index # A small utility to index nix store paths
    # https://github.com/utdemir/nix-tree
    nix-tree # A TUI to visualize the dependency graph of a nix derivation
    nvd # Nix/NixOS package version diff tool

    # misc
    gnupg
    caddy # A webserver with automatic HTTPS via Let's Encrypt(replacement of nginx)
    # A fast and polyglot tool for code searching, linting, rewriting at large scale
    # supported languages: only some mainstream languages currently(do not support nix/nginx/yaml/toml/...)
    ast-grep
    libnotify
    wireguard-tools # manage wireguard vpn manually, via wg-quick

    # Same-named `find`/`fd` guards (packages/find-no-remote). The system profile
    # carries them too, because PATH order between /etc/profiles/per-user/... and
    # /run/current-system/sw differs per context; here hiPrio beats pkgs.fd from
    # shells/fzf.nix inside this profile's buildEnv.
    (lib.hiPrio find-no-remote)

    # other core cli tools are installed at system-level
  ];
}
