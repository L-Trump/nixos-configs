{
  pkgs,
  lib,
  ...
}:
{
  programs.neovim = {
    enable = true;
    withPython3 = lib.mkDefault true;
    withRuby = lib.mkDefault true;
  };
}
