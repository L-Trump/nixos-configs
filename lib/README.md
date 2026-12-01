# Library

[The flake outputs](../outputs/default.nix) define `mylib = import ../lib { inherit lib; };` and pass it to host definitions and modules. Use `lib` for nixpkgs helpers and `mylib` for the functions in this directory.

## Assembling a host

A host definition supplies `nixos-modules` and optionally `home-modules`. If `home-modules` is non-empty, all three helpers add Home Manager for `myvars.username`, using the system's `pkgs`. They pass `mymodules` and `myhome` through to Home Manager.

| Helper | Result |
| --- | --- |
| [`nixosSystem`](./nixosSystem.nix) | A `nixosConfigurations.<name>` value. Home Manager also receives the NixOS module's `config` as `systemConfig`. |
| [`colmenaSystem`](./colmenaSystem.nix) | A `colmena.<name>` node module. The node name is the SSH target; `ssh-user` and `tags` set the deployment user and groups. |
| [`microvmInfra`](./microvmInfra.nix) | A guest definition for `microvm-infras.<name>`, not a runner package. `targetSystem` defaults to `system`; `restartIfChanged` is false. |

See [microvm-umy](../outputs/x86_64-linux/microvms/microvm-umy.nix) for all three calls side by side, including the separate runner output.

## Paths and generated config

- `mylib.relativeToRoot "home/default.nix"` returns a path relative to the repository root, regardless of where the caller lives.
- `imports = mylib.scanPaths ./.;` imports immediate subdirectories and `*.nix` entries except `default.nix`, in name order. A regular `README.md` is ignored; a `docs/` directory is **not**. In a scanned module directory, each imported subdirectory needs a `default.nix`.
- [`mylib.toKDL`](./toKDL.nix) renders an attribute set as KDL text for [Niri](../home/gui/wayland/niri/default.nix). For example, `mylib.toKDL { spawn-at-startup = [ "kitty" "--single-instance" ]; }` emits `spawn-at-startup "kitty" "--single-instance"`. For a node with children, use `_args` for positional arguments and `_props` for named properties; the other keys become children. `_position = "before"` or `"after"` orders a node relative to its siblings.
