# NixOS modules

Host outputs combine the shared [`nixos/default.nix`](./nixos/default.nix) entry with machine-specific modules from `hosts/<name>/modules/`. The output starts from a [preset](../outputs/config-presets/), applies host overrides and passes the resulting `mymodules` argument to the entry. This is where the import switches take effect; [`options.nix`](./options.nix) declares the corresponding `config.mymodules` options used by individual modules.

| Directory | When imported | What belongs here |
| --- | --- | --- |
| [`base/`](./base/) | Always | Shared Nix settings, overlays, packages and user account configuration. |
| [`nixos/base/`](./nixos/base/) | Always | NixOS essentials such as networking, SSH, localization, security and virtualization support. |
| [`nixos/desktop/`](./nixos/desktop/) | `mymodules.desktop.enable` | Machine-wide desktop support: hardware, fonts, Niri/Wayland, remote desktop and boot appearance. User keybindings, shell panels and desktop apps live in [`home/gui/`](../home/gui/). |
| [`nixos/server/`](./nixos/server/README.md) | Always | System services for any host, not just cloud servers. Most have individual `mymodules.server.*` switches; importing the directory does not start every service. |
| [`nixos/containers/`](./nixos/containers/) | `mymodules.virtualization.docker.enable` | Docker-backed OCI services and their shared network. Individual containers use `mymodules.server.*` switches too. |

Each of these directories has a `default.nix` that uses [`mylib.scanPaths`](../lib/default.nix) to import its immediate subdirectories and sibling `.nix` files (except `default.nix`). Put reusable service definitions here and machine-specific settings under [`hosts/`](../hosts/).

## Example: enable a backup service on a desktop

In the [`rog-ga502` host output](../outputs/x86_64-linux/hosts/rog-ga502.nix), the daily preset supplies desktop support. This is the override that adds Backrest, shown without the host's unrelated settings:

```nix
myconfigs.mymodules = lib.recursiveUpdate preset.mymodules {
  server.backrest.enable = true;
};
```

No extra import or server preset is needed: [`server/default.nix`](./nixos/server/default.nix) already imports [`backrest.nix`](./nixos/server/backrest.nix), which enables the systemd service when the switch is set. See the [server port table](./nixos/server/README.md) for its listener.
