{ config, ... }:
{
  # Enable the modern Nix CLI and flakes.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # nh wraps nixos-rebuild: it shows a package diff (nvd) and asks for
  # confirmation before activating, and finds this flake without --flake.
  programs.nh = {
    enable = true;
    flake = "${config.users.users.garro.home}/.dotfiles";

    # Without automatic garbage collection the store only grows: every rebuild
    # leaves its previous closure behind. Drop generations older than two
    # weeks, but always keep the last five so a long gap between rebuilds
    # never leaves the system without a rollback target.
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 14d --keep 5";
    };
  };

  # Periodically replace identical store files with hard links. Runs on a
  # timer instead of during every build (auto-optimise-store).
  nix.optimise.automatic = true;
}
