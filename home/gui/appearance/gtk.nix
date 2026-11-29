{
  config,
  pkgs,
  lib,
  ...
}:
{
  # Themes
  home.packages = with pkgs; [
    gtk3
    orchis-theme
    adwaita-icon-theme
    (lib.hiPrio tela-icon-theme)
  ];

  gtk = {
    enable = true;

    font = {
      name = "Microsoft YaHei UI";
      package = pkgs.vista-fonts-chs;
      size = 10;
    };
    gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
    gtk4.theme = config.gtk.theme;

    theme = {
      name = "Orchis-Light";
      package = pkgs.orchis-theme;
    };

    iconTheme = {
      name = "Tela";
      package = pkgs.tela-icon-theme;
    };
  };

  home.pointerCursor.gtk.enable = true;
}
