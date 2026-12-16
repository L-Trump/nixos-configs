{ ... }:
{
  # Let the XDG Location portal hand GeoClue's static Tokyo position to Chrome.
  dconf.settings."org/gnome/system/location" = {
    enabled = true;
    max-accuracy-level = "exact";
  };
}
