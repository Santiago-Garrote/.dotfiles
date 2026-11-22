{ pkgs, ... }:

{
  programs.steam = {
    enable = true;

    # Open the ports Steam Remote Play needs to stream to other devices.
    remotePlay.openFirewall = true;

    # Same Proton GE build that Lutris uses, selectable per game in Steam.
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
}
