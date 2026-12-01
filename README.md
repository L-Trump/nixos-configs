<h2 align="center">:snowflake: LTrump's Nix Config :snowflake:</h2>

<p align="center">
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/palette/macchiato.png" alt="Catppuccin Macchiato palette" width="400" />
</p>

This is the Nix code that builds my laptops, home lab and cloud servers. The laptops run Niri with
Dux Modular Shell (DMS); the servers share the same flake without pulling in a desktop. There are
also outputs for a MicroVM guest and an installer ISO.

The layout and documentation owe a lot to [Ryan4Yin's nix-config](https://github.com/ryan4yin/nix-config).
If you're new to flakes, his [NixOS & Flakes Book](https://nixos-and-flakes.thiscute.world/nixos-with-flakes/introduction-to-flakes)
is a better starting point than trying to deploy my machines. This flake uses my hardware definitions
and a private `mysecrets` input; borrow the pieces you want rather than switching to it as-is.

[Documentation index](./docs/README.md) · [Hosts](./hosts/README.md) · [Flake outputs](./outputs/README.md) · [Secrets](./secrets/README.md)

## How I read this config

Start with [one laptop](./outputs/x86_64-linux/hosts/laptop-mbgt14.nix). It selects the
[daily preset](./outputs/config-presets/daily.nix), overrides a few switches and lists the modules
that make up `matebook-gt14`. From there:

| If you're looking for… | Go to |
| --- | --- |
| Which machines get a feature | [Host definitions and presets](./outputs/README.md) |
| How a system service works | [NixOS modules](./modules/README.md) |
| What goes in a login shell, a development session or a desktop | [Home Manager](./home/README.md) |
| What is different on just one machine (hardware, persistence, monitors) | [Host inventory and per-host modules](./hosts/README.md) |
| How a local package becomes `pkgs.<name>` | [Packages](./packages/README.md) and [overlays](./overlays/README.md) |

## Components

| | NixOS (Wayland) |
| --- | :--- |
| **Window Manager** | [Niri](./home/gui/wayland/niri/) |
| **Desktop Shell** | [Dux Modular Shell (DMS)](./home/gui/dux-shell/) — bar, notifications, launcher, lock screen, control center and power menu |
| **Terminal Emulator** | [Kitty](./home/gui/terminal/kitty.nix) |
| **Terminal Multiplexer** | [Zellij](./home/core/shells/zellij/) and [tuios](./home/tui/tuios/) |
| **Shell** | [Fish](./home/core/shells/fish/) + [Starship](./home/core/shells/starship.nix) |
| **Editor / IDE** | [Helix](./home/core/editors/helix.nix), [Neovim](./home/core/editors/neovim.nix), [Zed](./home/gui/daily/zed-editor.nix) |
| **Networking** | [NetworkManager](./hosts/matebook-gt14/modules/core.nix) |
| **Input Method** | [Fcitx5 with FlyPY (小鹤音形)](./home/gui/fcitx5/), [vinput](./home/gui/vinput/) for voice input |
| **System Monitor** | [Bottom](https://github.com/ClementTsang/bottom) + DMS's built-in system monitor |
| **File Manager** | [nnn](./home/core/nnn/) + [Thunar](./modules/nixos/desktop/environments.nix) |
| **Music Player** | [go-musicfox](./home/gui/daily/go-musicfox/) |
| **Media Player** | [mpv](./home/gui/media.nix), [wiliwili](./home/gui/daily/media.nix) |
| **Image Viewer** | [vimiv](https://github.com/karlch/vimiv-qt), [imv](https://sr.ht/~exec64/imv/) |
| **Screenshot Software** | [Native DMS capture](./home/gui/wayland/niri/niri-conf.nix): region / fullscreen / scroll |
| **Screen Recording** | [OBS Studio](./home/gui/daily/media.nix) |
| **Fonts** | [Nerd Fonts](./modules/nixos/desktop/fonts.nix) |
| **Filesystem** | [Btrfs](./hosts/rog-ga502/modules/hardware-configuration.nix) subvolumes; a fresh `/` on every boot with [impermanence](./hosts/rog-ga502/modules/impermanence.nix) |

![Niri desktop](./_img/niri-fullview.webp)

![Dux Modular Shell](./_img/dms.webp)

## A few configurations worth borrowing

- [Dark mode](./home/gui/appearance/darkman.nix): darkman publishes the day/night preference; DMS follows it. See [how desktop settings are stored](./docs/desktop-state.md) before editing the generated files.
- [WeMeet on Wayland](./home/gui/daily/wemeet/) and [AnimeBoot](./modules/nixos/desktop/animeboot/) (GRUB + Plymouth).
- [Terminal mail](./home/tui/mail/): offlineimap syncs the mailbox, imapnotify watches for changes, and aerc reads it locally.
- [Campus VPN](./modules/nixos/desktop/vpn/) on the laptops; [EasyTier and Tailscale](./modules/nixos/server/sdwan.nix) for the private network.

## Checking a change

From a checkout with access to the pinned inputs, list the actual host names and evaluate the target
before building it. The output name isn't always the filename:

```sh
nix eval .#nixosConfigurations --apply builtins.attrNames --json
nix build .#nixosConfigurations.matebook-gt14.config.system.build.toplevel --dry-run --no-link
```

On the configured laptop, `just preview` builds for the **local hostname** and shows the diff against
`/run/current-system`; it doesn't switch. `just switch` activates the local system. For remote machines,
`just col <tag>` builds locally, transfers the closure and activates **all hosts with that tag**.
See the [host inventory](./hosts/README.md) before choosing a target, and the [Justfile](./Justfile)
for the recipes themselves.
