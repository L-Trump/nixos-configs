{
  config,
  pkgs,
  lib,
  myvars,
  ...
}:
{
  home.sessionVariables = {
    "GTK_USE_PORTAL" = 1;
  };

  # Give tools that ask for "the default terminal" a single source of truth
  # instead of each one guessing at x-terminal-emulator.
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "kitty.desktop" ];
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
      xdg-desktop-portal-termfilechooser
      xdg-desktop-portal-gnome
    ];
    config = {
      common.default = "*";
      niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
        "org.freedesktop.impl.portal.Access" = "gtk";
        "org.freedesktop.impl.portal.Notification" = "gtk";
        "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
      };
    };
  };

  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    cmd=${./ffnnn}
    create_help_file=0
    default_dir=$HOME/Downloads
    open_mode=suggested
    save_mode=suggested
  '';

  systemd.user.services.xdg-desktop-portal-termfilechooser = {
    Unit = {
      Description = "Portal service (terminal file chooser implementation)";
      PartOf = "graphical-session.target";
      After = "graphical-session.target";
    };
    Service = {
      Environment = "PATH=/run/wrappers/bin:/etc/profiles/per-user/${myvars.username}/bin:/run/current-system/sw/bin";
      Type = "dbus";
      BusName = "org.freedesktop.impl.portal.desktop.termfilechooser";
      ExecStart = "${pkgs.xdg-desktop-portal-termfilechooser}/libexec/xdg-desktop-portal-termfilechooser";
      Restart = "on-failure";
    };
  };
}
