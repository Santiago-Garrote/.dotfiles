{
  services.tailscale.enable = true;

  # DNS stays the network's own: without this, tailscaled would take over
  # /etc/resolv.conf with MagicDNS (its default is --accept-dns=true).
  services.tailscale.extraSetFlags = [ "--accept-dns=false" ];

  # Without MagicDNS the tailnet names don't resolve; the home server's is pinned
  # here (its Tailscale IP is stable) so its HTTPS addresses work from this laptop.
  networking.hosts."100.92.186.32" = [ "nixos.tail70aa47.ts.net" ];
  # This laptop's own name points at loopback, so services it hosts over HTTPS with
  # its Tailscale cert (e.g. ODK Central in data-collector) are reachable locally too.
  networking.hosts."127.0.0.1" = [ "laptop.tail70aa47.ts.net" ];

  # ODK Central (data-collector) for field devices on the tailnet only, not the LAN.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8443 ];
}
