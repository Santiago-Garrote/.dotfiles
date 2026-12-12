{ pkgs, ... }:

{
  # Podman is the only container engine on this machine; Docker stays disabled
  # (the default). Containers run rootless and daemonless as the regular user.
  virtualisation.podman = {
    enable = true;

    # Let containers on the default network resolve each other by name.
    defaultNetwork.settings.dns_enabled = true;
  };

  # Compose client only (no Docker engine); it talks to Podman's
  # Docker-compatible socket through DOCKER_HOST.
  environment.systemPackages = [ pkgs.docker-compose ];
}
