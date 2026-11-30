_: {
  programs.google-chrome = {
    enable = true;

    # https://wiki.archlinux.org/title/Chromium#Native_Wayland_support
    commandLineArgs = [
      "--ozone-platform-hint=auto"
      "--enable-features=WaylandWindowDecorations"
      # make it use text-input-v1, which works for kwin 5.27 and weston
      "--enable-wayland-ime"

      # allow extensions work on chrome:// page
      # "--extensions-on-chrome-urls"
      # "--disable-features=DisableExtensionsOnChromeUrlsSwitch"

      # enable hardware acceleration - vulkan api
      # "--enable-features=Vulkan"
    ];
  };

  home.sessionVariables = {
    "BROWSER" = "google-chrome";
  };
}
