{
  myvars,
  pkgs,
  ...
}:
let
  username = myvars.username;
  home = "/home/${username}";
  retentionDays = 30;
in
{
  # @root is recreated on every boot and impermanence bind-mounts ~/Documents &
  # co. from @persistent, so there is no single trash can here. glib picks the
  # home trash by st_dev but moves files with rename(2), which needs a shared
  # *mount*: a trash directory inside a bind mount always fails with EXDEV.
  # A symlink to a directory on @root satisfies both, because it adds no mount.
  # Trash contents then vanish at boot along with @root - the intended semantics.
  # Deletions inside the bind-mounted dirs still need `allowTrash = true` in the
  # host's impermanence.nix, which adds the x-gvfs-trash mount option.
  systemd.tmpfiles.rules = [
    # Must exist before the symlink is created at boot, or trash-put hits ENOENT
    # through the dangling link.
    "d ${home}/.trash 0700 ${username} users -"
    # L+ is idempotent. If a real Trash directory is still there, remove it once
    # first: L+ cannot replace a non-empty directory.
    "L+ ${home}/.local/share/Trash - - - - ${home}/.trash"
  ];

  # The .Trash-$uid directories spread over @persistent (files deleted inside the
  # bind mounts) are hidden from file managers and would silently eat disk.
  # trash-cli walks /proc/mounts, so this covers every mount point.
  systemd.services.trash-empty = {
    description = "Purge trash items older than ${toString retentionDays} days";
    script = ''
      ${pkgs.trash-cli}/bin/trash-empty ${toString retentionDays} -f
    '';
    # The bind mounts are brought up by local-fs.target.
    after = [ "local-fs.target" ];
    serviceConfig = {
      Type = "oneshot";
      User = username;
      Environment = [
        "HOME=${home}"
        "XDG_DATA_HOME=${home}/.local/share"
      ];
    };
  };

  systemd.timers.trash-empty = {
    description = "Timer for the trash-empty service";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      RandomizedDelaySec = "15min";
      Persistent = true; # catch up a run missed while the host was off
    };
  };
}
