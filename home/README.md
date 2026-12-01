# Home Manager modules

[`default.nix`](./default.nix) is the shared entry for the user's environment on NixOS. Each host output lists it in `home-modules` alongside any host-specific configuration (for example, [`hosts/rog-ga502/home/`](../hosts/rog-ga502/home/)). The [NixOS builder](../lib/nixosSystem.nix) adds Home Manager when that list is non-empty and imports it for `myvars.username`.

| Directory | When imported | What it configures |
| --- | --- | --- |
| [`core/`](./core/) | Always, with [`options.nix`](./options.nix) | Shells (Fish, Starship, Zellij), Helix and Neovim, Git, nnn and user XDG settings. |
| [`tui/`](./tui/) | `myhome.tuiExtra.enable` | Development tools for a terminal or SSH session. Mail, language servers, Pi, OpenClaw and tuios have their own switches. No desktop required. |
| [`gui/`](./gui/) | `myhome.desktop.enable` | Desktop applications and user-session settings: terminals, appearance, Fcitx5, XDG portals and the [Dux shell](./gui/dux-shell/). |
| [`gui/wayland/niri/`](./gui/wayland/niri/) | Within `gui/` | `myhome.desktop.niri.enable` applies the user's Niri settings and generates `niri/config.kdl`. Enabling the compositor system-wide is a [NixOS setting](../modules/nixos/desktop/wayland.nix). |
| [`gui/daily/`](./gui/daily/) | Within `gui/`, with `myhome.desktop.daily.enable` | Daily-use applications such as chat clients, office tools and WeMeet. |

## Preset defaults and host overrides

[`bare`](../outputs/config-presets/bare.nix) leaves `myhome.tuiExtra.enable` and `myhome.desktop.enable` off, so only `core/` is imported from this directory. [`server`](../outputs/config-presets/server.nix) extends `bare` but changes only `mymodules`: it adds no Home Manager settings of its own. [`daily`](../outputs/config-presets/daily.nix) also extends `bare`, not `server`. It enables both `tui/` and `gui/`, including mail, Pi, tuios, LSP (`lsp.lang = [ "all" ];`), Niri and the daily apps.

Two hosts show the difference between a preset and an override:

- [`aliyun-vm-sh`](../outputs/x86_64-linux/hosts/aliyun-vm-sh.nix) uses `myconfigs.myhome = preset.myhome;` unchanged. Its system services do not require the extra TUI layer.
- [`n100`](../outputs/x86_64-linux/hosts/n100.nix) also uses `server`, but enables `tuiExtra.enable` and `tuiExtra.lsp.enable` in its host definition. It does **not** set `lsp.lang`: `[ "nix" "bash" ]` is the default in [`home/options.nix`](./options.nix), not a host override. The GUI stays off.
