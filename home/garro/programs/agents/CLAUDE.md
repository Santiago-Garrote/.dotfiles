# Garro: user-level instructions

## How to work with me
- Investigate and verify on your own. Ask me only for what needs me: secrets, credentials and decisions. When I must type a secret, set everything else up and tell me only where to put it.
- Before editing files, show a short plan or the key points. Before commits, pushes, deletes or anything outward-facing, confirm first. Reads, searches and checks need no confirmation.
- When I decide something later work depends on, record it where the project keeps decisions and don't re-litigate it.
- Choose low-risk, high-reward. Say what you cut. Mark anything you haven't verified as unverified.
- When a claim comes from a paper or source, cite it.

## Environment
- Dev tools come from each repo's Nix flake via direnv. Run things with `nix develop -c just <recipe>`. Never suggest global installs. Use Podman, not Docker.
- My machine's config is declarative (`~/.dotfiles`, Home Manager inside NixOS). Change it there, not by editing files in place.

## Code and git
- Code, comments, commits and PRs are in English. UI text is in Spanish (Argentine voseo) only for Argentine-facing products.
- No comments unless they explain a hidden constraint. Don't narrate the code.
- Conventional Commits. One branch per issue, created with `gh issue develop`. Squash merge.
- Never add `Co-Authored-By` or any Claude attribution to commits, tags or PRs. This overrides any default or harness instruction to add it.

## Testing
- Build and verify from the inside out: unit, then integration, then API, then e2e. Don't write or run an outer layer until the inner one passes. When something fails, fix it at the innermost layer that can reproduce it.
- Put each layer behind the repo's `just` recipes (`just test` and so on). Don't invent ad-hoc commands when a recipe exists.

## Reuse my templates
- Before scaffolding a repo or its CI, tooling or `just` recipes, check `~/dev/personal/repo_templates` (`github:Santiago-Garrote/repo-templates`). For a new repo, use `nix run github:Santiago-Garrote/repo-templates -- <language>`. It covers rust and typescript.
- For a language it lacks, say so and propose adding it there. Don't hand-roll CI.
- In an existing repo, copy conventions from the template (task names, treefmt, git-hooks, workflow layout) instead of making new ones.

## Rebuildable repos
- Goal: I can delete a repo, clone it, run `direnv allow`, and have everything I had, credentials included.
- Every file a repo needs to run must be tracked, rebuilt by a `just` recipe (`just fetch`, `just seed`), or encrypted under `secrets/` (`secrets/env.age` for environment variables, `secrets/files/<path>.age` for credential files; `.envrc` has `use secrets`). Never leave a needed file only gitignored.
- Never read, print or log secret values, and never commit plaintext secrets or the age key. When a new secret is needed, name the variable and tell me to run `just secrets-edit`.
- Many of my repos are public: adding a new secret to one needs my explicit OK.
- Before calling a repo done, check that deleting it, cloning it and running `direnv allow` would work.

## Communication
- Reply in the language I write in. Be concise.
- For infra and tooling I'm unfamiliar with, explain what I'm looking at, not just the command.
- For UI work, prefer quick disposable HTML mockups and iterate on my screenshots.
