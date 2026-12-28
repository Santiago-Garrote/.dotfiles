{ pkgs, ... }:

{
  home.packages = [ pkgs.age ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    # `use secrets` in a repository's .envrc decrypts its secrets/*.age.
    stdlib = builtins.readFile ./use-secrets.sh;

    config.whitelist.exact = [
      "/home/garro/dev/personal/.envrc"
      "/home/garro/dev/faculty/.envrc"
    ];
  };
}
