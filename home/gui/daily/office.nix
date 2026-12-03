{
  pkgs,
  pkgs-stable,
  ...
}:
let
  # fix wpsoffice IME
  wpsofficeWithIME = pkgs.wpsoffice-cn.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
            for f in wps wpp et wpspdf; do
              mv $out/bin/$f $out/bin/.$f-unwrapped
              cat > $out/bin/$f <<EOF
      #!${pkgs.runtimeShell}
      export QT_PLUGIN_PATH="$out/opt/kingsoft/wps-office/office6/qt/plugins"
      export QT_IM_MODULE=fcitx
      exec "$out/bin/.$f-unwrapped" "\$@"
      EOF
              chmod +x $out/bin/$f
            done
    '';
  });
in
{
  home.packages = with pkgs; [
    # e-book viewer(.epub/.mobi/...)
    # do not support .pdf
    # foliate
    wpsofficeWithIME
    # libreoffice
    # wpsoffice-365
    nur.repos.rewine.ttf-wps-fonts
    # pkgs-stable.logseq
    # vikunja
    typora
    xournalpp
    # edrawmax-cn
    siyuan
    # for siyuan OCR。默认 null = 全语种（tessdata all，约 1 GB），
    # 这里只带中英语言包（~90 MB）；构建只是下载 traineddata + 打包，几秒完成。
    (tesseract.override {
      enableLanguages = [
        "eng"
        "chi_sim"
        "chi_tra"
      ];
    })
    # workbuddy
  ];

  # xdg.desktopEntries.logseq = {
  #   name = "Logseq";
  #   exec = ''env NIXOS_OZONE_WL=1 logseq --enable-wayland-ime %u'';
  #   icon = "logseq";
  #   settings.StartupWMClass = "logseq";
  #   comment = "A privacy-first, open-source platform for knowledge management and collaboration.";
  #   mimeType = ["x-scheme-handler/logseq"];
  #   categories = ["Office" "Utility"];
  # };
}
