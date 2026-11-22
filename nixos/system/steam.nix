{ pkgs, ... }:

{
  programs.steam = {
    enable = true;

    # Same Proton GE build that Lutris uses, selectable per game in Steam.
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
}
