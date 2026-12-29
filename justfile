# Tasks for this repository. Run `just` to list them.
#
# The master age key unlocks every file under secrets/ (docs/recreate-system.md, step 7).
# On a fresh machine `just` is not installed yet; run any recipe with:
#   nix shell nixpkgs#just nixpkgs#age -c just secrets-restore

key := env_var_or_default("AGE_KEY_FILE", env_var("HOME") + "/.config/age/key.txt")

default:
    @just --list

# Create the master key, protected by a passphrase. Leave the prompt empty to have age generate one.
secrets-init:
    #!/usr/bin/env bash
    set -euo pipefail
    [ ! -e secrets/master.key.age ] || { echo "secrets/master.key.age already exists; refusing to overwrite the master key" >&2; exit 1; }
    [ ! -e "{{key}}" ] || { echo "{{key}} already exists; refusing to overwrite it" >&2; exit 1; }
    mkdir -p secrets "$(dirname "{{key}}")"
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    tmp="$work/key"
    age-keygen -o "$tmp" 2>/dev/null
    echo "Choose the passphrase that will protect the master key."
    age -p -o secrets/master.key.age "$tmp"
    age-keygen -y "$tmp" > secrets/master.pub
    (umask 077 && cat "$tmp" > "{{key}}")
    age-keygen -y "{{key}}" > "$(dirname "{{key}}")/key.pub"
    echo "Created secrets/master.key.age and secrets/master.pub: git add both. Key installed at {{key}}."

# On a new machine: ask the passphrase and restore the master key, then run `nh os switch`.
secrets-restore:
    #!/usr/bin/env bash
    set -euo pipefail
    [ ! -e "{{key}}" ] || { echo "{{key}} already exists; nothing to do"; exit 0; }
    [ -e secrets/master.key.age ] || { echo "secrets/master.key.age is missing; run 'just secrets-init' first" >&2; exit 1; }
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    age -d secrets/master.key.age > "$work/key"
    mkdir -p "$(dirname "{{key}}")"
    install -m 600 "$work/key" "{{key}}"
    age-keygen -y "{{key}}" > "$(dirname "{{key}}")/key.pub"
    echo "Key restored at {{key}}. Now run: nh os switch (or sudo nixos-rebuild switch --flake .#laptop on a fresh install)."

# Encrypt FILE to secrets/NAME.age. New names also go in home/garro/programs/secrets/default.nix.
secrets-add name file:
    #!/usr/bin/env bash
    set -euo pipefail
    [ -e secrets/master.pub ] || { echo "secrets/master.pub is missing; run 'just secrets-init' first" >&2; exit 1; }
    age -R secrets/master.pub -o "secrets/{{name}}.age" "{{file}}"
    echo "Wrote secrets/{{name}}.age: git add it before rebuilding, flakes only see tracked files."
