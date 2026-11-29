{
  config,
  lib,
  ...
}:
{
  # A default, not an assertion: a host or VM module may override it.
  time.timeZone = lib.mkDefault "Asia/Shanghai";

  # Session-wide TZ so apps read the same zone as the system clock, instead of
  # each one falling back to /etc/localtime.
  environment.sessionVariables.TZ = config.time.timeZone;

  # British English over the US default: metric units, A4 paper and a 24-hour
  # clock instead of inches, Letter and AM/PM.
  # supportedLocales keeps its default value, which already covers C.UTF-8,
  # en_US and the default locale set here.
  i18n.defaultLocale = "en_GB.UTF-8";

  # en_GB only gets the currency wrong for China. Listing zh_CN here also pulls
  # it into the locale archive, so i18n.extraLocales is not needed.
  i18n.extraLocaleSettings.LC_MONETARY = "zh_CN.UTF-8";
}
