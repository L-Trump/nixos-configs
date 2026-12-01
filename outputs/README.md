# Flake Outputs

A small setup doesn't need a separate assembly file for each host. I use one here so I can see
what differs between my machines without reading the shared modules or changing their defaults.
See the [host inventory](../hosts/README.md) for machine names and Colmena tags.

## Folder structure

- [`default.nix`](default.nix) is the entry point imported by [`flake.nix`](../flake.nix). It
  combines public vars with overrides from the `mysecrets` input, prepares shared arguments and
  merges the platform outputs. `x86_64-linux` is the only configured platform.
- [`config-presets/`](config-presets/) defines the starting values for `mymodules` (NixOS) and
  `myhome` (Home Manager). Both `server` and `daily` extend `bare`, not each other.
- [`x86_64-linux/default.nix`](x86_64-linux/default.nix) uses Haumea to load the assembly files
  in [`hosts/`](x86_64-linux/hosts/) and [`microvms/`](x86_64-linux/microvms/). No central host
  list needs editing: the loader merges the attributes each file returns.

| Preset | What it enables before host overrides |
| --- | --- |
| [`bare`](config-presets/bare.nix) | Shared system and home base; optional features off. `iso` starts here and adds its desktop. |
| [`server`](config-presets/server.nix) | System auditing, Docker, EasyTier and the Nezha agent; keeps the base Home Manager config. |
| [`daily`](config-presets/daily.nix) | Niri desktop, remote desktop, Docker and EasyTier; adds TUI tools (mail, Pi, LSP, tuios) and daily GUI apps. |

## Following a host's imports

For example, [`laptop-mbgt14.nix`](x86_64-linux/hosts/laptop-mbgt14.nix) starts from `daily` and
uses `lib.recursiveUpdate` for its `myconfigs.mymodules` and `myconfigs.myhome` overrides. The
assembly passes those values and two module lists to the [system and Colmena helpers](../lib/):

- `nixos-modules`: `secrets/modules`, [`modules/nixos/default.nix`](../modules/nixos/default.nix)
  and the host's `modules/`. The shared entry imports `modules/base`, NixOS `base` and `server`,
  and `modules/options.nix`; it adds `desktop` when the desktop is enabled and `containers` when
  Docker is enabled. Importing the server modules does not turn on every service.
- `home-modules`: [`home/default.nix`](../home/default.nix), `secrets/home` and, where needed,
  the host's `home/`. The shared entry imports `home/options.nix` and `home/core` for everyone;
  `myhome.tuiExtra.enable` adds `home/tui` and `myhome.desktop.enable` adds `home/gui`.

Keep the named arguments at the top of an assembly when adapting it: Haumea supplies them to
`@args`, and the helpers use them even when the file itself does not reference them directly.

## What the flake exports

| Output | Use |
| --- | --- |
| `nixosConfigurations.<name>` | NixOS system configuration for each entry in the inventory, including the ISO and guest. |
| `colmenaHive` / `colmena` | Prepared hive for Colmena 0.5+ / raw hive (`meta` plus nodes) for legacy evaluation. The ISO is not a node. |
| `microvm-infras.microvm-umy` | Guest definition for a MicroVM host to import; exporting it does not start a VM. |
| `packages.x86_64-linux` | `iso` is the install image; `microvm-umy` is the guest runner. Other packages come from [`packages/default.nix`](../packages/default.nix). |
| `formatter.x86_64-linux` | `nixfmt-tree`, used by `nix fmt`. |
| `darwinConfigurations`, `debugAttrs`, `evalTests` | Empty Darwin set, internal debugging data, and an eval-test aggregator (no platform tests wired up). |

## Checking a configuration

From the repository root, this syntax check needs only the public source; it does not evaluate imports:

```sh
nix-instantiate --parse outputs/x86_64-linux/hosts/laptop-mbgt14.nix >/dev/null
```

With the locked inputs available (host evaluation needs `mysecrets`), list the exported names,
then preview the build for **one** host. Neither command builds or activates the system:

```sh
nix eval --no-write-lock-file --json .#nixosConfigurations --apply builtins.attrNames
nix build --no-write-lock-file --dry-run --no-link .#nixosConfigurations.matebook-gt14.config.system.build.toplevel
```

`just test` evaluates `evalTests`, but the platform's test loader is commented out; it is not a
host check. `just col` applies to a tag and `just switch` activates locally. Neither is a preview.
