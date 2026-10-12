{ pkgs, ... }:

let
  videoPlayer = "org.videolan.VLC.desktop";
in
{
  home.packages = with pkgs; [
    ffmpeg-full
    vlc
    zathura
  ];

  # pax/lazypax read this var before ever falling back to xdg-open, so it
  # keeps zathura as their viewer independently of the xdg-open PDF default.
  home.sessionVariables.PAX_PDF_VIEWER = "zathura";

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "video/mp4" = videoPlayer;
      "video/x-matroska" = videoPlayer;
      "video/webm" = videoPlayer;
      "video/quicktime" = videoPlayer;
      "video/x-msvideo" = videoPlayer;
      "video/x-ms-wmv" = videoPlayer;
      "video/mpeg" = videoPlayer;
      "video/ogg" = videoPlayer;
      "video/x-flv" = videoPlayer;
    };
  };
}
