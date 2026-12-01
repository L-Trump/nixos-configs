# Variables

`vars/` holds shared public values, not module options. [default.nix](./default.nix) defines the user identity and authorized **public** keys, and imports the three sets below. [outputs/default.nix](../outputs/default.nix) builds `myvars = lib.recursiveUpdate vars secret-vars`, with `secret-vars` from the `mysecrets` input. On a conflict the private value wins; lists are replaced, not appended. Modules receive `myvars` as an argument. Keep passwords, private keys and tokens out of this directory.

| Set | Where to make a change |
| --- | --- |
| [`networking`](./networking.nix) | Change `hostsAddr.easytier.<host>.ipv4` for an EasyTier address. The same table generates `hostsRecord` (`<host>.ltnet` and optional `domainPrefix` aliases) and `ssh.extraConfig` (`<host>` and `<host>.ltnet`, with optional `ssh.user` / `ssh.port`). Physical interfaces, addresses and gateways belong under `hostsAddr.physical`; `nameservers` and `nameservers6` are DNS lists. |
| [`containers`](./containers.nix) | Pin an OCI image by `image` and `digest`. Optional `latestTag` selects the tag checked by the updater (default: `latest`), not the reference used at runtime. |
| [`nixpkgs-config`](./nixpkgs-config.nix) | Set nixpkgs policy: unfree packages and exceptions for insecure packages. This is passed as `nixpkgs.config` on hosts and as `config` when importing the stable and unstable package sets. |

For example, [the SiYuan container](../modules/nixos/containers/siyuan-server.nix) reads its pin as follows; changing the pin does not enable the service:

```nix
let container = myvars.containers.siyuan-server;
in "${container.image}@${container.digest}"
```

To refresh the public pins, run [`./scripts/update_containers.sh`](../scripts/update_containers.sh) from the repository root and review `git diff -- vars/containers.nix`. The script queries the registries with `skopeo` and rewrites changed digests for **all** entries.
