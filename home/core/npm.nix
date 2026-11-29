{ config, ... }:
{
  # make `npm install -g <pkg>` happey
  home.file.".npmrc".text = ''
    prefix=${config.home.homeDirectory}/.npm
    registry=https://registry.npmmirror.com
  '';
}
