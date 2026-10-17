{ pkgs, ... }:

{
  home.packages = with pkgs; [
    vesktop
    inkscape
    krita
    blender
    signal-desktop
    prismlauncher
    pdfcraft
  ];

  # Without an explicit default, xdg-open resolves PDFs to Krita (registered
  # via krita_pdf.desktop).
  xdg.mimeApps.defaultApplications."application/pdf" = "ai.storyteller.pdfcraft.desktop";
}
