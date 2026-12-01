# Packages

[default.nix](./default.nix) is the package index. A subdirectory is not an export: only attributes returned by the index become package names. Most entries call a local recipe; `edrawmax` and `edrawmax-cn` call the same recipe with different arguments. `niri` and `colmena` come directly from flake inputs.

## Add a package

1. Put the derivation in `packages/<name>/default.nix`, with any patches or update script next to it. [sidecar](./sidecar/default.nix) is a Go example with source and vendor hashes and a version check.
2. Register it in `packages/default.nix`, e.g. `sidecar = pkgs.callPackage ./sidecar { };`. Use a scoped `callPackage` if the recipe needs it (see `libsForQt5.callPackage` for `edrawmax`).
3. Use `pkgs.sidecar` in a system or Home Manager package list, or build the flake package from the repository root:

   ```sh
   nix build --no-link .#sidecar
   ```

These are two different paths to the index. The [host overlay](../overlays/packages.nix) imports it with `pkgs = prev`; [flake outputs](../outputs/default.nix) import it with `nixpkgs.legacyPackages.${system}` for `packages.${system}` (currently `x86_64-linux`). The latter does not inherit host overlays or host nixpkgs policy: a name such as `workbuddy`, which needs `pkgs.nur`, cannot rely on the host's NUR overlay there. Conversely, `iso` and the MicroVM runner are flake packages supplied by host definitions, not entries in this index.
