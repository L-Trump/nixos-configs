{
  pkgs,
  lib,
  myhome,
  pyclipsync,
  ...
}:
let
  cfg = myhome.desktop.niri;
in
{
  imports = [
    ./niri
    pyclipsync.homeModules.default
  ]
  ++ lib.optionals cfg.enable [
    ./swaylock.nix
  ];

  config = lib.mkIf cfg.enable {
    home.pointerCursor.x11.enable = true;
    programs.rofi = {
      enable = true;
      settings.dpi = lib.mkForce 96;
      package = pkgs.rofi;
    };

    # QQ draws a Wayland window but copies through the X11 CLIPBOARD, which
    # xwayland-satellite bridges only while an X11 window has focus.
    services.pyclipsync.enable = true;

    home.packages = with pkgs; [
      # snipaste
      wl-clipboard-rs
      grim
      slurp
      swappy
      acpi
      mpvpaper
      xrdb
    ];
  };
}
