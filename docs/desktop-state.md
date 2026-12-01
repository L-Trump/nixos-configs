# Desktop settings: which file do I edit?

A change made in a settings window can disappear on the next activation, survive every rebuild, or
show up immediately in `git diff`. It depends on who owns the file. Here are the cases I most often
need to tell apart on the laptops.

| Setting | Edit here | What activation does |
| --- | --- | --- |
| Niri bindings, layout and outputs | [Shared settings](../home/gui/wayland/niri/niri-conf.nix); put machine-specific outputs in the host's `home/niri.nix`. | [Renders](../home/gui/wayland/niri/default.nix) the merged settings to `~/.config/niri/config.kdl`. Edit the Nix source, not the generated KDL. |
| DMS bar, dock and launcher | [dms-settings.nix](../home/gui/dux-shell/dms-settings.nix); [plugin settings](../home/gui/dux-shell/dms-plugin-settings.nix) are separate. | Home Manager owns `~/.config/dms/settings.json`. Use `dms ipc call settings dump` to inspect the live settings when working out which key to change. |
| DMS wallpaper, hidden tray items, per-app overrides | Change the running session for this desktop; edit [dms-session.nix](../home/gui/dux-shell/dms-session.nix) for a fresh user's defaults. | The [activation hook](../home/gui/dux-shell/default.nix) seeds `~/.local/state/dms/session.json` **only if absent**. Changing the seed doesn't reset an existing session. |
| tuios keybindings | [config.toml](../home/tui/tuios/config.toml), or the tuios settings page. | The [module](../home/tui/tuios/default.nix) links to the checkout at `~/nixos-configs`, outside the Nix store. The program can write changes back into the repo. |
| go-musicfox theme and player | [config.toml](../home/gui/daily/go-musicfox/config.toml). | The app can replace the link when saving; the [module](../home/gui/daily/go-musicfox/default.nix) restores the declared version on activation. Copy runtime edits back if you want to keep them. |

Activation and reboot are different boundaries. The laptops reset their root filesystem at boot.
If a **new mutable directory** needs to survive, check the persistence list for the right machine:
[MateBook](../hosts/matebook-gt14/modules/impermanence.nix) or [ROG](../hosts/rog-ga502/modules/impermanence.nix).
A generated config can be recreated; an application database or a user-created profile generally cannot.
