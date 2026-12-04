{
  lib,
  pkgs,
  ...
}:
let
  retentionDays = 30;
in
{
  # Trash design (matters on the impermanence hosts; the x-gvfs-trash side is
  # documented in hosts/<host>/modules/impermanence.nix):
  #
  # @root is recreated on every boot and impermanence bind-mounts ~/Documents &
  # co. from @persistent, so there is no single trash can here. glib picks the
  # home trash by st_dev but moves files with rename(2), which needs a shared
  # *mount*: a trash directory inside a bind mount always fails with EXDEV.
  # A symlink to a directory on @root satisfies both, because it adds no mount.
  # Trash contents then vanish at boot along with @root - the intended semantics.
  # Deletions inside the bind-mounted dirs still need `allowTrash = true` in the
  # host's impermanence.nix, which adds the x-gvfs-trash mount option.
  #
  # Create the symlink in HM (user-owned), not systemd.tmpfiles: `L+` as root
  # would create the missing ~/.local parent as root and break the later HM
  # activation on a fresh home or the installer ISO.
  home.activation.trash = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.local/share"
    if [ ! -e "$HOME/.trash" ]; then
      run mkdir -m 0700 "$HOME/.trash"
    fi
    if [ ! -L "$HOME/.local/share/Trash" ]; then
      # remove old dir
      run rm -rf "$HOME/.local/share/Trash"
      run ln -s "$HOME/.trash" "$HOME/.local/share/Trash"
    fi
  '';

  # The .Trash-$uid directories spread over @persistent (files deleted inside the
  # bind mounts) are hidden from file managers and would silently eat disk.
  # trash-cli walks /proc/mounts, so this covers every mount point.
  #
  # A user timer is enough: it only runs while a session exists (no linger on any
  # host), and trashing itself needs a desktop session. The login session cannot
  # start before the bind mounts, so no local-fs ordering is needed here either.
  systemd.user.services.trash-empty = {
    Unit.Description = "Purge trash items older than ${toString retentionDays} days";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.trash-cli}/bin/trash-empty ${toString retentionDays} -f";
    };
  };

  systemd.user.timers.trash-empty = {
    Unit.Description = "Timer for the trash-empty service";
    Timer = {
      OnCalendar = "daily";
      RandomizedDelaySec = "15min";
      Persistent = true; # catch up a run missed while the host was off
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
