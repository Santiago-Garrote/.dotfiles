{ pkgs, ... }:

{
  home.packages = with pkgs; [
    vesktop
    inkscape
    krita
    blender
    signal-desktop
    zapzap
    prismlauncher
    pdfcraft
  ];

  # Without an explicit default, xdg-open resolves PDFs to Krita (registered
  # via krita_pdf.desktop).
  xdg.mimeApps.defaultApplications."application/pdf" = "ai.storyteller.pdfcraft.desktop";
  # whatsapp:// links (click-to-chat) open in ZapZap, the WhatsApp Web client.
  xdg.mimeApps.defaultApplications."x-scheme-handler/whatsapp" = "com.rtosta.zapzap.desktop";
}
