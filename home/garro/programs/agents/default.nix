{
  pkgs,
  claudeCodePackage,
}:

let
  profiles = import ../dev-profiles/profiles.nix;

  # Every directory Claude Code may read its config from: the default one, plus
  # the CLAUDE_CONFIG_DIR that dev-profiles exports for each account.
  configDirs = [
    ".claude"
  ]
  ++ map (account: ".claude/accounts/${account}") (
    pkgs.lib.unique (map (profile: profile.claudeAccount) (builtins.attrValues profiles))
  );

  # Complete user-level settings. Language servers are intentionally absent:
  # they are enabled per project (see README.md).
  settings = pkgs.writeText "claude-settings.json" (
    builtins.toJSON {
      model = "sonnet";
      theme = "dark";
      agentPushNotifEnabled = true;
      # No Claude attribution in commits or pull requests; no-coauthor.sh backs it up.
      attribution = {
        commit = "";
        pr = "";
      };
      permissions.deny = [
        "Bash(git push --force*)"
        "Bash(git push -f *)"
        "Bash(git commit --no-verify*)"
        "Bash(git push --no-verify*)"
        "Read(~/.secrets/**)"
        "Read(~/.ssh/**)"
        "Read(~/.config/age/**)"
        "Read(**/.env)"
        "Read(**/.env.*)"
        "Read(**/*.pem)"
      ];
      enabledPlugins."diagram-design@diagram-design" = true;
      extraKnownMarketplaces.diagram-design.source = {
        source = "github";
        repo = "cathrynlavery/diagram-design";
      };
      hooks = {
        PreToolUse = [
          {
            matcher = "Bash";
            hooks = [
              {
                type = "command";
                command = "$HOME/.claude/hooks/no-coauthor.sh";
                timeout = 10;
              }
            ];
          }
        ];
        Stop = [
          {
            hooks = [
              {
                type = "command";
                command = "$HOME/.claude/hooks/context-alert.sh";
                timeout = 10;
              }
            ];
          }
        ];
      };
    }
  );
in

{ lib, ... }:

{
  home.packages = [ claudeCodePackage ];

  home.file = {
    ".claude/hooks/context-alert.sh" = {
      source = ./hooks/context-alert.sh;
      executable = true;
    };
    ".claude/hooks/no-coauthor.sh" = {
      source = ./hooks/no-coauthor.sh;
      executable = true;
    };
  }
  # CLAUDE_CONFIG_DIR replaces ~/.claude, so every config dir needs its own copy.
  // lib.listToAttrs (
    map (dir: lib.nameValuePair "${dir}/CLAUDE.md" { source = ./CLAUDE.md; }) configDirs
  );

  # settings.json must remain a writable regular file because Claude Code
  # rewrites it, so Home Manager cannot symlink it from the Nix store. It is
  # regenerated from scratch on every activation: anything not declared above
  # is dropped, which keeps this repository the single source of truth.
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${lib.concatMapStringsSep "\n" (dir: ''
      mkdir -p "$HOME/${dir}"
      ${pkgs.jq}/bin/jq . ${settings} > "$HOME/${dir}/settings.json"
    '') configDirs}
  '';
}
