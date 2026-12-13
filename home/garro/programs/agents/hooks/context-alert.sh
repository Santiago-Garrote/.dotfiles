#!/usr/bin/env bash
# Stop hook: warn once per session when context passes THRESHOLD tokens.
THRESHOLD=${CONTEXT_ALERT_THRESHOLD:-150000}

input=$(cat)
transcript=$(printf '%s' "$input" | grep -o '"transcript_path":"[^"]*"' | head -1 | sed 's/.*:"//;s/"$//')
session=$(printf '%s' "$input" | grep -o '"session_id":"[^"]*"' | head -1 | sed 's/.*:"//;s/"$//')
[ -f "$transcript" ] || exit 0

marker_dir="$HOME/.claude/hooks/.context-alerted"
[ -n "$session" ] && [ -f "$marker_dir/$session" ] && exit 0

# Context = input + cache creation + cache read tokens of the latest API call.
tokens=$(grep -o '"usage":{[^}]*}' "$transcript" | tail -1 | awk '
  { n = 0
    for (k in a) delete a[k]
    while (match($0, /"(input_tokens|cache_creation_input_tokens|cache_read_input_tokens)":[0-9]+/)) {
      s = substr($0, RSTART, RLENGTH); sub(/.*:/, "", s); n += s
      $0 = substr($0, RSTART + RLENGTH)
    }
    print n }')
[ -n "$tokens" ] && [ "$tokens" -gt "$THRESHOLD" ] || exit 0

if [ -n "$session" ]; then
  mkdir -p "$marker_dir" && touch "$marker_dir/$session"
fi
k=$((tokens / 1000))
printf '{"systemMessage":"Context is at ~%sk tokens (over %sk). Consider /compact or starting a new conversation."}\n' "$k" "$((THRESHOLD / 1000))"
