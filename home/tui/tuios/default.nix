{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myhome.tuiExtra.tuios;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.tuios ];

    # tuios watches config.toml and its settings page writes it back, so link the
    # checked-in file out-of-store instead of into the store.
    xdg.configFile."tuios/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-configs/home/tui/tuios/config.toml";

    # Inside tuios, force the guest TERM to xterm-kitty.
    programs.fish.interactiveShellInit = ''
      # TUIOS keeps TERM=xterm-256color for terminfo compatibility, even though
      # this host's terminal emulators (kitty and Ghostty) both speak the Kitty
      # graphics protocol and TUIOS forwards it. Force the guest TERM to
      # xterm-kitty so graphics-aware apps do not disable themselves; its
      # terminfo entry comes with kitty.
      if set -q TUIOS_ENV
          set -gx TERM xterm-kitty
      end
    '';
  };
}
