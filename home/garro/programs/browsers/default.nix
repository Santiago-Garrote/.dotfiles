{ ... }:

let
  browser = "firefox.desktop";
in
{
  programs.firefox.enable = true;

  # Links, HTML files and xdg-open go to Firefox.
  xdg.mimeApps.defaultApplications = {
    "text/html" = browser;
    "application/xhtml+xml" = browser;
    "x-scheme-handler/http" = browser;
    "x-scheme-handler/https" = browser;
    "x-scheme-handler/about" = browser;
    "x-scheme-handler/unknown" = browser;
  };
}
