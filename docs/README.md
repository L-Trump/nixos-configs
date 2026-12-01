# Documentation

If you're new here, start with [the overview and screenshots](../README.md), then follow one
[host](../hosts/README.md) through its [flake output](../outputs/README.md). The directory guides
stay next to the code they describe.

| I want to… | Start here |
| --- | --- |
| Find a machine, check its deployment tags or add another host | [Hosts](../hosts/README.md) |
| Understand what `bare`, `server` and `daily` enable, or check a target without switching | [Flake outputs](../outputs/README.md) |
| Add a system option, service or container | [NixOS modules](../modules/README.md) · [service ports](../modules/nixos/server/README.md) |
| Change a shell, editor or desktop application | [Home Manager](../home/README.md) · [desktop settings and persistence](desktop-state.md) |
| Package an application or override a package | [Packages](../packages/README.md) · [overlays](../overlays/README.md) |
| Find shared host data, or see how modules are discovered | [Variables](../vars/README.md) · [library helpers](../lib/README.md) |
| Give a service a runtime credential | [Secrets management](../secrets/README.md) |

## Notes next to the code

- [Zellij](../home/core/shells/zellij/README.md) and [Fcitx5 / FlyPY](../home/gui/fcitx5/README.md).
- [Unattended RustDesk on Wayland](../packages/rustdesk-unattended-wayland/README.md).
- [Repository conventions](../AGENTS.md) for maintaining these machines. The [shared agent rules](../agents/README.md) are different: they apply across projects, not just to this flake.
