# Hosts

This directory holds the parts of my NixOS configuration that belong to one machine.
For the preset, feature switches and Colmena tags, look at the host's [assembly file](../outputs/README.md).

## Host inventory

These are the configurations exported by the flake, not a list of machines known to be online.
Every Colmena node has its own name as a tag; the last column shows **additional** tags only.

| Host | Machine / purpose | Preset | Extra tags |
| --- | --- | --- | --- |
| `matebook-gt14` | My main laptop, Huawei MateBook GT14 (2024) | `daily` | — |
| `rog-ga502` | My old laptop, ASUS ROG Zephyrus G15 (2020, GA502IV) | `daily` | — |
| `n100` | N100 NUC at home, my Proxmox homelab | `server` | `all`, `home` |
| `rhcg-lab-server` | Dell Vostro 3710, lab server and agent workstation | `server` | — |
| `aliyun-vm-sh` | Aliyun VM in Shanghai | `server` | `vm-sh`, `all`, `vps` |
| `aliyun-vm-sh-qi` | Lightweight Aliyun VM in Shanghai | `server` | `vm-sh-qi`, `all`, `vps` |
| `aliyun-vm-hk` | Aliyun VM in Hong Kong | `server` | `vm-hk`, `all`, `vps` |
| `llyun-vm-jp` | Langlangyun VM in Tokyo | `server` | `vm-jp`, `all`, `vps` |
| `gx-vm-js` | Guanxingyun VM in Suqian, Jiangsu | `server` | `vm-js` |
| `jcloud` | jCloud VM in Shanghai | `server` | — |
| `chick-vm-cd` | Bigchick VM in Chengdu, Sichuan | `server` | `vm-cd` |
| `qfynat` | QFYIDC NAT VPS in Hubei | `server` | — |
| `tencent-vm-jp` | Tencent Cloud VM in Japan | `server` | — |
| `microvm-umy` | MicroVM guest with my daily-use config | `daily` | — |
| `iso` | Install/live image with Niri | `bare` | Not a Colmena node |

`all` is a tag, not a synonym for the whole hive. The five VPS entries from `gx-vm-js` through
`tencent-vm-jp` retain their outputs but have `all` and `vps` commented out. That excludes them
from those two tag selections, not from an unfiltered deployment.

## How to add a new host

1. Start with `hosts/<name>/modules/default.nix` (for a guest, `hosts/microvms/<name>/modules/`).
   Put the machine's own hardware, boot, networking and persistence settings here. Don't reuse
   another host's disk UUIDs or root-reset logic. Add `home/default.nix` alongside `modules/` only
   for user settings specific to this host, such as Niri outputs or lan-mouse. These entry points
   use `mylib.scanPaths ./.`: sibling `.nix` files and subdirectories are imported automatically.
2. Adapt the closest assembly under [`outputs/x86_64-linux/hosts/`](../outputs/x86_64-linux/hosts/)
   or [`microvms/`](../outputs/x86_64-linux/microvms/). Match `name` to `networking.hostName`, not
   necessarily the filename (`laptop-mbgt14.nix` exports `matebook-gt14`). Select a preset,
   override only this host's switches and include its `home/` in `home-modules` if present.
   Start with the name tag only; add batch tags deliberately.
3. If the host joins EasyTier, add its address under `hostsAddr.easytier` in
   [`vars/networking.nix`](../vars/networking.nix); the `.ltnet` hosts records and SSH aliases
   derive from it. Add `hostsAddr.physical` where the machine's LAN config needs it. Keep keys
   and credentials out of this tree; see the public [secrets guide](../secrets/README.md).
4. [Check the configuration without activating it](../outputs/README.md#checking-a-configuration).
   Deployment is a separate decision: confirm the exact node and build locally for public VPS
   hosts rather than using `--build-on-target`.
