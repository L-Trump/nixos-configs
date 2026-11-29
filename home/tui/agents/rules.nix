{ config, ... }:
let
  # One canonical rules file, projected into the fixed path each agent reads.
  # Out of store, so an edit applies on the next session without a rebuild.
  rules = "${config.home.homeDirectory}/nixos-configs/agents/ltpi-rules.md";
  link = config.lib.file.mkOutOfStoreSymlink rules;
in
{
  home.file = {
    ".pi/agent/AGENTS.md".source = link;
    ".codex/AGENTS.md".source = link;
    ".agents/AGENTS.md".source = link;
  };
}
