{
  # Enable the modern Nix CLI and flakes.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Without automatic garbage collection the store only grows: every rebuild
  # leaves its previous closure behind. Keep two weeks of generations for
  # rollbacks and let GC drop everything older.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Periodically replace identical store files with hard links. Runs on a
  # timer instead of during every build (auto-optimise-store).
  nix.optimise.automatic = true;
}
