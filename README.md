# .dotfiles

Santiago's NixOS and Home Manager configuration. Host `laptop`, user `garro`.
Credentials live in `secrets/`, encrypted, and unlock with one passphrase.

## Restore everything from zero

You need two things: a machine with NixOS installed (user `garro`, with a
network connection) and the passphrase. The passphrase is in Bitwarden, in the
item **dotfiles master age key**. Nothing else is required.

Fresh NixOS has flakes turned off, so set this once in the terminal you use:

```bash
export NIX_CONFIG='experimental-features = nix-command flakes'
```

**1. Clone.** The repository is public, so no SSH key is needed yet.

```bash
nix shell nixpkgs#git -c git clone https://github.com/Santiago-Garrote/.dotfiles ~/.dotfiles
cd ~/.dotfiles
```

**2. Restore the master key.** It asks for the passphrase. Nothing is shown
while you type or paste. This must happen before step 3.

```bash
nix shell nixpkgs#just nixpkgs#age -c just secrets-restore
```

It ends with `Key restored at ~/.config/age/key.txt`.

**3. Apply the system.**

```bash
sudo env NIX_CONFIG="$NIX_CONFIG" nixos-rebuild switch --flake ~/.dotfiles#laptop
```

This installs everything and decrypts your SSH keys, `ssh/config`, the three
`gh` logins, the Gradle token and the release app key into place.

**4. Check.**

```bash
ssh -T git@github.com     # Hi Santiago-Garrote!
gh auth status            # logged in
```

From now on, rebuild with `nh os switch`.

### Not restored by this

Sign in to these by hand:

- Tailscale (`sudo tailscale up`), Wi-Fi networks, `claude /login`, `az login`
- Firefox, Signal, Discord, Steam
- Your repositories: clone them into `~/dev/personal` and `~/dev/faculty`. Git
  and SSH pick the right identity from the folder.
- The `.env` files inside each repository. They are not encrypted yet, so they
  are lost if a repository is deleted.

### If something goes wrong

- **Wrong passphrase:** it says so and leaves no key behind. Try again, copying
  from Bitwarden.
- **`secrets-restore` says the key already exists:** it was restored already.
- **Ran step 3 before step 2:** the credentials are simply missing. Run step 2,
  then `systemctl --user restart agenix`, or rebuild again.
- **Different hardware:** `nixos/hardware-configuration.nix` is for this laptop
  only. Replace it with the output of `nixos-generate-config --show-hardware-config`
  and review the other machine-specific files in
  [docs/recreate-system.md](docs/recreate-system.md).
- **Passphrase lost:** nothing in `secrets/` can be recovered. Create a new key
  with `just secrets-init` after moving `secrets/` aside, then encrypt every
  credential again.

## How the secrets work

- `secrets/master.key.age` is one age key, encrypted with the passphrase. It is
  public on purpose, so the passphrase is the only protection and must stay
  strong.
- Every other `secrets/*.age` file is encrypted to that key.
  `home/garro/programs/secrets/default.nix` lists where each one is restored.
  The agenix Home Manager module decrypts them at login.
- Repositories use the same key through `use secrets` in their `.envrc`
  (`secrets/env.age`, plus `secrets/files/<path>.age`).

Add a credential:

```bash
just secrets-add <name> <file>   # then add <name> to the module's list if it is new
git add secrets/                 # a flake only sees files git tracks
nh os switch
```

More detail: [docs/recreate-system.md](docs/recreate-system.md),
[AGENTS.md](AGENTS.md).
