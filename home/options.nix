{
  lib,
  config,
  ...
}:
with lib;
let
  kdlType =
    with lib.types;
    nullOr (oneOf [
      bool
      int
      float
      str
      path
      (attrsOf kdlType)
      (listOf kdlType)
    ]);
in
{
  options.myhome = {
    tuiExtra = {
      enable = mkEnableOption "Extra TUI configs (mainly for developing)";
      mail.enable = mkEnableOption "E-Mail related";
      openclaw.enable = mkEnableOption "OpenClaw agent (via home-manager)";
      agy-cli.enable = mkEnableOption "Antigravity CLI (agy)";
      pi = {
        enable = mkEnableOption "Pi agent (via home-manager)";
        pi-web.enable = mkEnableOption "pi-web (web UI for the pi coding agent)";
      };
      tuios.enable = mkEnableOption "tuios (terminal window manager)";
      lsp = {
        enable = mkEnableOption "Enable language server protocols programs";
        lang = mkOption {
          type = types.listOf (
            types.enum [
              "nix"
              "json"
              "docker"
              "markdown"
              "sql"
              "protobuf"
              "c"
              "python"
              "rust"
              "go"
              "lua"
              "bash"
              "web"
              "all"
            ]
          );
          default = [
            "nix"
            "bash"
          ];
          description = "Enabled languages";
        };
      };
    };
    desktop = {
      enable = mkEnableOption "Enable Desktop Environment";
      niri = {
        enable = mkEnableOption "Niri WM" // {
          default = true;
        };
        settings = mkOption {
          type = types.submodule { freeformType = kdlType; };
          default = { };
          description = "Niri Configuration";
        };
      };
      daily.enable = mkEnableOption "Daily stuffs";
      daily.game.enable = mkEnableOption "Games";
    };
  };
}
