{
  typography = {
    interface = "IBM Plex Mono Nerd";
    # Must be an installed fontconfig family: an unknown name silently falls
    # back to a proportional font, which breaks terminals and the ASCII grid.
    monospace = "BlexMono Nerd Font Mono";
    display = "DSEG7 Classic";

    sizes = {
      small = 10;
      medium = 12;
      large = 14;
      clockDigit = 58;
    };
  };

  geometry = {
    radius = 0;
    borderWidth = 1;

    gapInner = 5;
    gapOuter = 10;

    spacingSmall = 3;
    spacingMedium = 8;
  };

  motion = {
    enabled = true;
    widgetFadeMs = 120;
  };

  # CRT treatment for the ship console surfaces (bar, desktop, launcher).
  effects = {
    scanlineOpacity = 0.12;
    scanlineSpacing = 3;
    vignetteOpacity = 0.55;
    glowBlur = 0.45;
    glowOpacity = 0.7;
    flicker = true;
  };

  opacity = {
    widgetVisible = 1.0;
    widgetHidden = 0.0;
  };
}
