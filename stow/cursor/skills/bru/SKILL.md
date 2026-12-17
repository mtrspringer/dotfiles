---
name: bru
description: >-
  Print and run Homebrew commands as bru, the shell function that updates
  install/Brewfile. Use whenever suggesting, editing, or running brew,
  Homebrew, brew bundle, or Brewfile changes, including install, uninstall,
  update, upgrade, cleanup, and autoremove.
---

# Use `bru`, not `brew`

`bru` is the user's Homebrew wrapper in `oh-my-zsh/plugins/brew-bundle/brew-bundle.plugin.zsh`. It runs `brew` with the same arguments, then, for commands that change what is installed, rewrites the global Brewfile via `bbd`.

## Always emit `bru`

In commands you show the user and in commands you run, write `bru` wherever you would have written `brew`.

```zsh
bru install jq
bru uninstall node
bru upgrade
bru cleanup
bru autoremove
```

This includes flags and formulae: `bru uninstall --ignore-dependencies node`.

Read-only Homebrew invocations go through `bru` too (`bru info`, `bru list`, `bru deps`, `bru uses`, `bru search`). Those subcommands do not rewrite the Brewfile.

## What `bru` updates

After `install`, `uninstall`, `update`, `upgrade`, `cleanup`, or `autoremove`, `bru` runs `bbd`:

```zsh
brew bundle --global dump --formula --cask --tap --mas --vscode --go --npm --force
```

`HOMEBREW_BUNDLE_FILE` and `HOMEBREW_BUNDLE_FILE_GLOBAL` point at `install/Brewfile` in this repo. A plain `brew install` or `brew uninstall` leaves that file stale. Do not bypass `bru` to avoid the dump.

`npm install -g` / `npm uninstall -g` are not brew subcommands, so they do not dump. After changing global npm packages that the Brewfile should track, run `bbd`.
