{
  lib,
  runCommandLocal,
  findutils,
  fd,
}:

# find(1)/fd(1) guards that never descend into network-backed mounts (the
# CloudDrive FUSE mount under ~/Waytech blocks on I/O with no timeout, which is
# indistinguishable from a hang).
#
# Installed as `find` and `fd` into BOTH the system profile
# (modules/base/packages.nix) and the user profile (home/core/packages.nix) with
# lib.hiPrio, because which profile directory comes first in PATH depends on the
# context: the fish login shell has /run/current-system/sw/bin before
# /etc/profiles/per-user/<user>/bin, while the systemd user environment has it
# the other way round. meta.priority only settles the buildEnv collision inside
# one profile; it cannot reorder PATH. So each profile carries the guard and
# beats the real package *in that profile*.
#
# Consequence: the guard REPLACES findutils' `find` / fd's `fd` in the profile,
# so the scripts never look for a "real" binary on PATH -- the real ones are
# substituted for @real@ at build time. A PATH lookup could only ever find other
# copies of the guard, and would cost two forks on every invocation.
runCommandLocal "find-no-remote"
  {
    meta = {
      description = "find/fd wrappers that skip network/FUSE mounts";
      longDescription = ''
        Guard directory traversal from outside the configured filesystem types,
        including all FUSE subtypes. Explicit starts on or inside those mounts
        are intentional. Do not use -xdev: impermanence bind mounts need not
        have the same device number as the home directory.

        find prunes using the starting point's own spelling. It refuses unsafe
        post-order traversals, opaque start lists and conflicting roots. When
        following links from a disjoint tree, it checks possible mount aliases.
        fd adds root-relative directory excludes in a single invocation. It
        refuses ambiguous multi-root exclusions, external --follow searches
        and unknown option syntax; it does not globally exclude basenames.

        This is not a sandbox: examining a mount point may require metadata
        I/O, and commands launched by find or fd can do their own traversal.
      '';
      priority = 5;
    };
  }
  ''
    install -Dm755 ${./find.sh} $out/bin/find
    install -Dm755 ${./fd.sh} $out/bin/fd

    substituteInPlace $out/bin/find --replace-fail '@real@' ${lib.escapeShellArg "${findutils}/bin/find"}
    substituteInPlace $out/bin/fd --replace-fail '@real@' ${lib.escapeShellArg "${fd}/bin/fd"}
  ''
