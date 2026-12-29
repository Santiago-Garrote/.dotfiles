# Recreate the System

This document describes the steps needed to recreate Santiago's NixOS laptop
from this repository.

The repository is the source of truth for NixOS and Home Manager
configuration. Secrets and SSH private keys are stored here only encrypted,
under `secrets/`, and unlock with one master age key whose passphrase is the
only thing to remember (see step 7). Browser profiles and other machine-local
state are intentionally not stored here.

## 1. Install NixOS

Install NixOS on the target machine using the normal installer.

During partitioning and installation, make sure the generated hardware
configuration matches the target machine. This repository contains
`nixos/hardware-configuration.nix` for the current laptop and should only be
reused on the same hardware or after careful review.

## 2. Clone the Dotfiles

Clone this repository into the expected path:

```bash
git clone <repository-url> /home/garro/.dotfiles
cd /home/garro/.dotfiles
```

The flake expects the host configuration to be available from this repository.

## 3. Review Machine-Specific Files

Before activation, review:

```bash
nixos/hardware-configuration.nix
nixos/system/state-version.nix
home/garro/core/identity.nix
```

Do not change `system.stateVersion` or `home.stateVersion` during recreation
unless intentionally migrating state semantics.

## 4. Validate Without Activating

Run the repository validation script:

```bash
./scripts/validate
```

For a direct flake check:

```bash
nix flake check
```

If new untracked files are present during local development, validate the
working tree with:

```bash
nix flake check path:/home/garro/.dotfiles
```

## 5. Build Without Activating

Build the system closure without switching the running system:

```bash
nix build /home/garro/.dotfiles#nixosConfigurations.laptop.config.system.build.toplevel
```

This catches build issues without activating the configuration.

## 6. Activate the System

After validation and build succeed, activate the configuration:

```bash
sudo nixos-rebuild switch --flake /home/garro/.dotfiles#laptop
```

Home Manager is integrated as a NixOS module, so this command also applies the
user configuration for `garro`.

## 7. Restore Secrets and SSH Identities

Secrets are committed encrypted (`secrets/*.age`) to one master age key. The key
itself is committed as `secrets/master.key.age`, protected by a passphrase.
Because this repository is public, that passphrase is the only protection: use a
strong one.

Cloning this repository over HTTPS needs no SSH key. After step 2 and before
step 6, restore the master key:

```bash
nix shell nixpkgs#just nixpkgs#age -c just secrets-restore
```

It asks for the passphrase and writes `~/.config/age/key.txt` (mode 600). The next
rebuild then decrypts the SSH private keys into `~/.ssh/` and the
other credentials into place through the agenix Home Manager module, so
`git clone` over SSH works afterwards. Each project decrypts its own
`secrets/*.age` with `direnv allow`.

First-time setup, on the current machine only:

```bash
just secrets-init                                  # create key + passphrase
just secrets-add ssh-id_ed25519 ~/.ssh/id_ed25519
```

The names `secrets-add` accepts are listed in `home/garro/programs/secrets/default.nix`.
A secret is only declared once its `.age` file exists. Add them one at a time
and run a switch after the first, to confirm decryption works, before encrypting
the SSH keys. Keep an offline copy of each key until then.

## 8. Development Profiles

Home Manager creates these profile roots:

```text
~/dev/personal
~/dev/faculty
```

Git repositories under each root automatically receive the matching Git
identity and SSH configuration.

Direnv is configured with an exact allowlist for the generated profile
`.envrc` files, so these two profile roots should not require a manual
`direnv allow` after activation.

## 9. Manual State Not Covered

Recreate or restore these outside the repository:

- SSH agent state.
- Live logins, which are account sign-ins and not files: Tailscale (`tailscale up`), Wi-Fi networks, `claude /login`, `az login`, Firefox, Signal, Discord and Steam.
- Your repositories under `~/dev`: clone them by hand.
- GPG keys.
- Browser profiles and login sessions.
- Password stores and credentials.
- Downloaded games, Flatpak application state, and other large user data.
- Project secrets live encrypted in each repository (`secrets/`), not here.

Do not add plaintext versions of these files to Git.
