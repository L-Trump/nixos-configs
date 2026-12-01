# Server modules

The modules in this directory configure services on my servers and desktops. Docker services live in [`../containers/`](../containers/).

## Default port mappings

| Service            | Listening Address          | Note                                |
| ------------------ | -------------------------- | ----------------------------------- |
| easytier           | 0.0.0.0:11010–11012        | SD-WAN; RPC on localhost:15888      |
| caddy              | Per-host Caddyfile         | Reverse proxy                       |
| duplicati          | localhost:8200             | Backup UI                           |
| homepage-dashboard | Port 8225                  | Dashboard; bind address not set here |
| redis-juicefs-meta | et-ip:6379                 | JuiceFS metadata                    |
| juicefs-s3-gateway | 0.0.0.0:8260               | JuiceFS S3 gateway                  |
| juicefs-webdav     | 0.0.0.0:8261               | JuiceFS WebDAV gateway              |
| minio              | :9096 / :9097              | S3 API / console                    |
| rustdesk-server     | Service configuration      | Signal and relay                    |
| rustdesk-api        | Host network               | No Docker port mapping              |
| vaultwarden        | localhost:8222             | Password manager                    |
| nezha-server       | et-ip/localhost:8008       | Nezha dashboard                     |
| kopia              | localhost:51515            | Backup service                      |
| backrest           | localhost:9898             | Restic backup UI                    |
| syncthing          | Not set in shared module   | [n100 user GUI](../../../hosts/n100/home/syncthing.nix): 0.0.0.0:8384 |
| openlist           | Application configuration  | File server                         |
| hubproxy           | Application configuration  | Registry proxy                      |
| immich (ml)        | et-ip/localhost:3003       | Immich machine learning             |
| siyuan-server      | et-ip/localhost:6806       | SiYuan                              |
| ncm-api            | et-ip/localhost:6816       | NetEase Cloud Music API             |
| cloudreve-master   | et-ip/localhost:5212       | Cloudreve master node               |
| xpipe-webtop       | et-ip/localhost:6790       | Container port 3000                 |
| authentik          | 0.0.0.0:6900 / :6903       | HTTP / proxy HTTP; [other listeners](./authentik.nix) use loopback |
| sshwifty           | localhost:8182             | Web SSH client                      |
| rustical           | localhost:6826             | DAV server                          |
| code-server        | et-ip:6829                 | VS Code in the browser              |
| sub2api            | et-ip/localhost:6835       | LLM API gateway; container port 8080 |
| novnc-websockify   | localhost:6884             | noVNC token relay                   |
| rhcg-site-publish  | Private module             | Lab static site uploader            |
| lab-cms            | Private module             | Lab CMS                             |
| openviking-server  | localhost:1933             | Context database                    |

**Note:** `et-ip` is the host's EasyTier IPv4 address; `et-ip/localhost` means the port is published on both addresses. The table lists host-side listeners, not firewall rules.
