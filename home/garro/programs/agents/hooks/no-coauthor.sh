#!/usr/bin/env bash
# PreToolUse hook on Bash: block commits, tags and PRs that carry Claude
# attribution. Backstop for the `attribution` setting; it cannot see a message
# passed through -F or an editor.
input=$(cat)

printf '%s' "$input" | grep -qiE 'co-authored-by|generated with \[?claude' || exit 0
printf '%s' "$input" | grep -qE 'git (commit|merge|tag|am|rebase)|gh (pr|release|issue)' || exit 0

echo "Blocked: no Claude attribution (Co-Authored-By / 'Generated with Claude Code') in commits, tags or PRs. Retry without it." >&2
exit 2
