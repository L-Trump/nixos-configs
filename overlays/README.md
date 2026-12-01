# Overlays

[The base NixOS module](../modules/base/overlays.nix) imports [default.nix](./default.nix). Its `imports` list is explicit: each entry is a **NixOS module** that sets `nixpkgs.overlays`, not a `final: prev:` function to import directly. Home Manager shares the resulting `pkgs` via `useGlobalPkgs`.

| Module | What it adds to `pkgs` |
| --- | --- |
| [`packages.nix`](./packages.nix) | Every name in the [local package set](../packages/README.md), using `prev` as the base package set. This can replace an existing name such as `niri`. |
| [`nurs.nix`](./nurs.nix) | The default overlays from the `nur` and `nix-vscode-extensions` inputs. |
| [`tools.nix`](./tools.nix) | `mkScriptsPackage name src` installs a single file or the files of a flat directory as executables in `$out/bin`. `mkFontPackage name src` collects fonts from a directory tree into `$out/share/fonts`. |

For example, [home/gui/scripts](../home/gui/scripts/default.nix) installs its `bin/` scripts with:

```nix
home.packages = [ (pkgs.mkScriptsPackage "my-scripts" ./bin) ];
```

To expose one more package, add it to `packages/default.nix`; no new overlay is needed. To add a separate overlay module, list it in `overlays/default.nix`.
