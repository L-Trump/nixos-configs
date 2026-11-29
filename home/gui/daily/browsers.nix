{
  config,
  pkgs,
  lib,
  ...
}:
{
  home.packages = with pkgs; [
    firefox
    # microsoft-edge
  ];

  home.sessionVariables = {
    "MOZ_USE_XINPUT2" = 1;
  };
}
