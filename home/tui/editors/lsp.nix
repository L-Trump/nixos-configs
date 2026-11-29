{
  pkgs,
  pkgs-unstable,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf;
  inherit (builtins) elem;
  cfg = config.myhome.tuiExtra.lsp;
in
{
  config = mkIf cfg.enable {
    home.packages =
      with pkgs;
      (
        lib.optionals ((elem "all" cfg.lang) || (elem "nix" cfg.lang)) [
          #-- nix
          nil
          nixd
          statix # Lints and suggestions for the nix programming language
          deadnix # Find and remove unused code in .nix source files
          nixfmt # Nix Code Formatter
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "json" cfg.lang)) [
          #-- json like
          terraform-ls
          jsonnet
          jsonnet-language-server
          taplo # TOML language server / formatter / validator
          yaml-language-server
          actionlint # GitHub Actions linter
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "docker" cfg.lang)) [
          #-- dockerfile
          hadolint # Dockerfile linter
          dockerfile-language-server
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "markdown" cfg.lang)) [
          #-- markdown
          marksman # language server for markdown
          glow # markdown previewer
          pandoc # document converter
          hugo # static site generator
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "sql" cfg.lang)) [
          #-- sql
          sqlfluff
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "protobuf" cfg.lang)) [
          #-- protocol buffer
          buf # linting and formatting
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "c" cfg.lang)) [
          #-- c/c++
          cmake
          cmake-language-server
          gnumake
          checkmake
          # c/c++ compiler, required by nvim-treesitter!
          gcc
          gdb
          # c/c++ tools with clang-tools, the unwrapped version won't
          # add alias like `cc` and `c++`, so that it won't conflict with gcc
          # llvmPackages.clang-unwrapped
          clang-tools
          lldb
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "python" cfg.lang)) [
          #-- python
          uv # python project package manager
          (python3.withPackages (
            ps: with ps; [
              # python language server
              ty
              ruff

              # my commonly used python packages
              jupyter
              ipython
              pandas
              numpy
              requests
              pyquery
              pyyaml
              toml # TOML writing; reading uses stdlib tomllib
              protobuf # protocol buffer compiler
            ]
          ))
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "rust" cfg.lang)) [
          #-- rust
          # nixpkgs toolchain (cached); switch to rust-overlay if a pinned
          # toolchain or extra components are needed.
          rustc
          rust-analyzer
          cargo # rust package manager
          rustfmt
          clippy # rust linter
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "go" cfg.lang)) [
          #-- golang
          go
          gomodifytags
          iferr # generate error handling code for go
          impl # generate function implementation for go
          # gotools # contains tools like: godoc, goimports, etc.
          gopls # go language server
          delve # go debugger
        ]
        # ++ lib.optionals ((elem "all" cfg.lang) || (elem "java" cfg.lang)) [
        #   # -- java
        #   jdk25
        #   gradle
        #   maven
        #   spring-boot-cli
        #   jdt-language-server
        # ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "lua" cfg.lang)) [
          #-- lua
          stylua
          lua-language-server
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "bash" cfg.lang)) [
          #-- bash
          bash-language-server
          shellcheck
          shfmt
        ]
        ++ lib.optionals ((elem "all" cfg.lang) || (elem "web" cfg.lang)) [
          #-- Web Development
          nodejs_24
          pnpm
          typescript
          typescript-language-server
          bun
          # HTML/CSS/JSON/ESLint language servers extracted from vscode
          vscode-langservers-extracted
          tailwindcss-language-server
          emmet-ls
        ]
        ++ [
          #-- common miscs
          proselint # English prose linter

          #-- Optional Requirements:
          prettier # common code formatter
          ripgrep # recursively searches directories for a regex pattern
        ]
      );
  };
}
