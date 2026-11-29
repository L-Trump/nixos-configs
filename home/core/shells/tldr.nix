_: {
  # The cache is refreshed by home-manager's weekly systemd timer
  # (`services.tldr-update`, on by default with `enableAutoUpdates`), so
  # tealdeer's own `updates.auto_update` stays off.
  #
  # `archive_source` has to be a base URL: tealdeer appends the per-language
  # archive name itself. The mirror keeps updates off GitHub, which this host
  # cannot rely on.
  programs.tealdeer = {
    enable = true;
    settings = {
      display = {
        compact = false;
        use_pager = true;
      };
      updates = {
        archive_source = "https://ghfast.top/https://github.com/tldr-pages/tldr/releases/latest/download";
        download_languages = [
          "en"
          "zh"
        ];
      };
    };
  };
}
