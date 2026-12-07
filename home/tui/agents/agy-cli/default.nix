{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.myhome.tuiExtra.agy-cli;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
    ];
  };
}
