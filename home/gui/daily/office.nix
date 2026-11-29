{
  pkgs,
  pkgs-stable,
  ...
}:
{
  home.packages = with pkgs; [
    # e-book viewer(.epub/.mobi/...)
    # do not support .pdf
    # foliate
    wpsoffice-cn
    libreoffice
    # wpsoffice-365
    nur.repos.rewine.ttf-wps-fonts
    # pkgs-stable.logseq
    # vikunja
    typora
    xournalpp
    # edrawmax-cn
    siyuan
    tesseract # for siyuan OCR, ~1GB space consumption
    workbuddy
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
