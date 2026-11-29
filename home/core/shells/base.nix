{
  config,
  ...
}:
{
  # Tools installed outside Nix.
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin/custom_scripts"
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/go/bin"
    "${config.home.homeDirectory}/.cargo/bin"
    "${config.home.homeDirectory}/.npm/bin"
  ];

  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  home.shellAliases = {
    nv = "nvim";
    clr = "clear";
    ssh = "TERM=xterm-256color command ssh";
  };
}
