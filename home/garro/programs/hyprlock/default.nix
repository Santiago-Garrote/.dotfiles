{ theme, ... }:

let
  wallpaper = ../../../../assets/wallpapers/industrial-amber.png;
  colors = theme.colors;
  rgb = value: "rgb(${value})";
  rgba = value: alpha: "rgba(${value}${alpha})";
in
{
  programs.hyprlock = {
    enable = true;

    settings = {
      general = {
        hide_curson = true;
        ignore_empty_input = true;
        immediate_render = true;
      };

      background = [
        {
          monitor = "eDP-1";
          path = "${wallpaper}";

          color = rgb colors.background;
          blur_passes = 0;
          brightness = 0.68;
        }
      ];

      # Access-restricted console: a diamond lock glyph, the warning, a
      # seven-segment clock and a CODE> prompt, stacked on the center line.
      shape = [
        {
          monitor = "eDP-1";

          size = "56, 56";
          rotate = 45;
          position = "0, 215";

          color = rgba colors.background "00";
          border_size = 2;
          border_color = rgb colors.accent;
          rounding = theme.geometry.radius;

          halign = "center";
          valign = "center";
        }
      ];

      "input-field" = [
        {
          monitor = "eDP-1";

          size = "340, 40";
          position = "0, -75";

          halign = "center";
          valign = "center";

          outline_thickness = theme.geometry.borderWidth;
          rounding = theme.geometry.radius;

          dots_size = 0.18;
          dots_spacing = 0.28;
          dots_center = true;

          fade_on_empty = false;

          inner_color = rgba theme.colors.background "E6";
          outer_color = rgb theme.colors.accent;
          font_color = rgb theme.colors.accent;

          check_color = rgb theme.colors.success;
          fail_color = rgb theme.colors.error;
          capslock_color = rgb theme.colors.warning;

          placeholder_text = "CODE&gt; _";
          check_text = "VERIFYING_";
          fail_text = "ACCESS DENIED // ATTEMPT $ATTEMPTS";

          font_family = theme.typography.monospace;
        }
      ];
      label = [
        {
          monitor = "eDP-1";

          text = "SESSION // LOCKED";
          color = rgb theme.colors.accent;

          font_size = 13;
          font_family = theme.typography.monospace;

          position = "24, -18";
          halign = "left";
          valign = "top";
        }

        {
          monitor = "eDP-1";

          # Nerd Font lock glyph, centered inside the diamond shape.
          text = "";
          color = rgb theme.colors.accent;

          font_size = 18;
          font_family = theme.typography.monospace;

          position = "0, 215";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = "ACCESS RESTRICTED";
          color = rgb theme.colors.accent;

          font_size = 22;
          font_family = theme.typography.monospace;

          position = "0, 145";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = "CREW AUTHORIZATION REQUIRED TO RESUME SESSION // $USER";
          color = rgb theme.colors.muted;

          font_size = 11;
          font_family = theme.typography.monospace;

          position = "0, 112";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = "$TIME";
          color = rgb theme.colors.accent;

          font_size = 46;
          font_family = theme.typography.display;

          position = "0, 40";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = ''cmd[update:60000] date +"%a %b %d %Y" | tr '[:lower:]' '[:upper:]' '';
          color = rgb theme.colors.muted;

          font_size = 11;
          font_family = theme.typography.monospace;

          position = "0, -15";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = "AWAITING INPUT // ENTER TO AUTHORIZE";
          color = rgb theme.colors.muted;

          font_size = 11;
          font_family = theme.typography.monospace;

          position = "0, -125";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "eDP-1";

          text = "ESC CLEAR // ENTER AUTH";
          color = rgb theme.colors.muted;

          font_size = 11;
          font_family = theme.typography.monospace;

          position = "-24, 18";
          halign = "right";
          valign = "bottom";
        }
      ];
    };
  };
}
