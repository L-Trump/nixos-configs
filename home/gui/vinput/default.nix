{
  inputs,
  pkgs,
  ...
}:
let
  vinputPkg = inputs.fcitx5-vinput.packages.${pkgs.stdenv.hostPlatform.system}.fcitx5-vinput-lite;
in
{
  # The addon itself comes in through `fcitx5.addons`; Home Manager installs it.
  i18n.inputMethod.fcitx5.addons = [ vinputPkg ];

  systemd.user.services = {
    # voice input daemon
    vinput-daemon = {
      Unit = {
        Description = "Fcitx5 Vinput voice input daemon";
        After = [
          "graphical-session.target"
          "pipewire.service"
        ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Type = "dbus";
        BusName = "org.fcitx.Vinput";
        ExecStart = "${vinputPkg}/bin/vinput-daemon";
        Environment = [ "VINPUT_ASR_LIBOPUS_PATH=${pkgs.libopus}/lib/libopus.so.0" ];

        Restart = "on-failure";
        RestartSec = 3;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };

  # MenuKey opens the command palette; set it to right Ctrl. `CommandKeys`
  # (voice command on the selection) defaults to right Ctrl and outranks
  # `MenuKey`, so clear it or the palette never opens. List options use
  # fcitx5's `[Option]` + `0=` form, not upstream's `[Trigger]` shorthand.
  xdg.configFile."fcitx5/conf/vinput.conf" = {
    text = ''
      [MenuKey]
      0=Control_R

      [CommandKeys]
    '';
    # fcitx5 rewrites this file at runtime, like `profile` and `config`.
    force = true;
  };
}
