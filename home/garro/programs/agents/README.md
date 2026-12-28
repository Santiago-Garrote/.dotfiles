# Claude Code

This module is the single inventory of the Claude Code setup. Anything not
listed here is not part of the declared environment.

`settings.json` is regenerated from `default.nix` on every activation, for
`~/.claude` and for each account directory exported by `dev-profiles`
(`CLAUDE_CONFIG_DIR`). Edits made through `/config` are overwritten.

| Piece | Source | Why |
| --- | --- | --- |
| `claude` binary | `claude-code` flake input | The tool itself |
| `diagram-design` plugin | `enabledPlugins` | Architecture and flow diagrams |
| `context-alert.sh` Stop hook | `hooks/` | Warns once per session when the context passes 200k tokens |
| `no-coauthor.sh` PreToolUse hook | `hooks/` | Blocks commits, tags and PRs that carry Claude attribution; `attribution` is also blank |
| `permissions.deny` | `default.nix` | No force-push or `--no-verify`; no reading of `.env`, `*.pem`, `~/.ssh`, `~/.secrets`, the age key |
| `CLAUDE.md` | `CLAUDE.md` | User-level instructions, copied into every config dir (accounts replace `~/.claude`) |

Plugins are installed by Claude Code at first launch; Nix only enables them.

## Removed on purpose

`codebase-memory-mcp`, `mattpocock-skills`, Impeccable and the global
language-server plugins were dropped for lack of use.

## Language servers per project

Language servers are not global. In each repository:

1. Add the server (`jdt-language-server`, `rust-analyzer`, ...) to the
   `devShell`, so direnv puts it on `PATH` only there.
2. Commit `.claude/settings.json` enabling its plugin:

   ```json
   { "enabledPlugins": { "jdtls-lsp@claude-plugins-official": true } }
   ```
