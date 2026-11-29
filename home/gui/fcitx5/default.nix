{ pkgs, ... }:
{
  # flypy (小鹤音形) table input method: dictionary + engine definition.
  home.file.".local/share/fcitx5/table/flypy.dict".source = ./flypy.dict;
  home.file.".local/share/fcitx5/inputmethod/flypy.conf".source = ./flypy.conf;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    # Wayland frontend: apps talk to fcitx5 over text-input-v3, so the GTK/Qt IM
    # module environment variables are deliberately left to the module.
    fcitx5.waylandFrontend = true;
    fcitx5.addons = [
      pkgs.qt6Packages.fcitx5-configtool
      pkgs.qt6Packages.fcitx5-chinese-addons
      pkgs.fcitx5-gtk
    ];
  };
}
