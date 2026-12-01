{
  pkgs,
  lib,
  config,
  ...
}:
let
  # musicfox spawns one mpv per track over JSON IPC and calls it by name
  # (`[player.mpv] bin = "mpv-musicfox"` in config.toml). The HM mpv wrapper
  # injects its own `--script=<mpris|uosc|thumbfast|...>`, which would register
  # a second MPRIS player next to musicfox's own and load UI scripts nobody
  # sees here. `--load-scripts=no` stops autoloading from ~/.config/mpv/scripts,
  # `--scripts-clr` clears the list the wrapper already queued.
  mpv-musicfox = pkgs.writeShellScriptBin "mpv-musicfox" ''
    # Pin the wrapper into PATH so this also works under a stripped systemd PATH.
    export PATH=${lib.makeBinPath [ config.programs.mpv.finalPackage ]}''${PATH:+:$PATH}
    exec mpv --load-scripts=no --scripts-clr "$@"
  '';
in
{
  home.packages = [ mpv-musicfox ];

  # go-musicfox rewrites config.toml at runtime (in-app theme switch, `musicfox
  # upgrade-config`) with a temp file plus rename, which would replace a plain
  # symlink with a regular file. Same approach as fcitx5's `profile`: force the
  # declarative copy back on every activation. Runtime edits persist until the
  # next rebuild and are then reset; copy them back here manually to keep them.
  xdg.configFile."go-musicfox/config.toml" = {
    source = ./config.toml;
    force = true;
  };
}
