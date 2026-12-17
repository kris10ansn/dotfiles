<div align="center">
  <img src="https://dotfiles.github.io/images/dotfiles-logo.png" width="300" align="center" />
  
  <h3 align="center">My dotfiles</h3>

  <p align="center">My personal configuration files for programs I use on my linux machines.</p>
</div>

<br />

## Overview

This repo lives directly in `$HOME`, so every file is tracked in place. The
[`.gitignore`](../.gitignore) ignores everything by default and re-includes only
what is worth tracking.

Setup is [Manjaro Linux](https://manjaro.org/) with KDE Plasma, `zsh` as the
shell, and Neovim / VSCodium as editors.

## Contents

### [`.config/zsh/`](../.config/zsh) — shell configuration

Sourced via `ZDOTDIR="$HOME/.config/zsh"`.

- **[`.zshrc`](../.config/zsh/.zshrc)** — entry point. Loads Powerlevel10k instant prompt,
  the Manjaro zsh config/prompt, `fzf` key bindings, [`zoxide`](https://github.com/ajeetdsouza/zoxide),
  and `nvm`, then sources the files below.
- **[`environment.zsh`](../.config/zsh/environment.zsh)** — `PATH` additions and env vars
  (Android SDK, Java, pnpm, .NET, `EDITOR=nvim`, etc.).
- **[`aliases.zsh`](../.config/zsh/aliases.zsh)** — shortcuts such as `code`→`codium`,
  `v`→`nvim`, `ll`→`exa -la`, plus quick-edit aliases for the configs themselves.
- **[`functions.zsh`](../.config/zsh/functions.zsh)** — helpers including `mkcd`, `cdclone`,
  a few git shortcuts, and `ccommit` — an AI-generated Conventional Commits
  helper that pipes the current branch name, a summary of the changed files, and
  the staged diff through `codex exec`.

### [`.config/nvim/`](../.config/nvim) — Neovim configuration

A minimal [`init.lua`](../.config/nvim/init.lua) using the built-in `vim.pack` plugin
manager. Plugins: [catppuccin](https://github.com/catppuccin/nvim) (theme),
[mini.pick](https://github.com/echasnovski/mini.pick) (fuzzy picker),
[oil.nvim](https://github.com/stevearc/oil.nvim) (file explorer), and
[nvim-lspconfig](https://github.com/neovim/nvim-lspconfig).

### [`.config/VSCodium/`](../.config/VSCodium) — VSCodium / VS Code configuration

User-level `settings.json`, `keybindings.json`, `snippets/`, and a Prettier
setup (`.prettierrc.json` + `package.json` with `prettier-plugin-sort-json`).

### [`.local/bin/`](../.local/bin) — scripts

- **[`vm-running-tray`](../.local/bin/vm-running-tray)** — tray icon for each
  libvirt VM, with virt-manager's actions in its menu. Plasma hides the icons of
  VMs that are off. Runs as a
  [systemd user service](../.config/systemd/user/vm-running-tray.service). Needs
  `libvirt-python`, `python-gobject`, `libdbusmenu-gtk3` and `virt-manager`.

## Tracking a file or folder

```sh
dotfiles-include ~/some/folder
```

This function (from [`dotfiles-include.zsh`](../.config/zsh/modules/dotfiles-include.zsh))
adds it to `.gitignore` and stages it. Folders also get a `.git` file that
points to this repo.

Git, editors and the prompt only find this repo from `~` and from folders with
that file. `GIT_CEILING_DIRECTORIES` in `.config/zsh/environment.zsh` and the
prompt hook in `.config/zsh/modules/p10k.zsh` keep it out of all others.

Never run `git clean -x` here: it deletes ignored files, which is the rest of
the home folder.

## Setup on a new machine

Git won't overwrite existing files, so move any that are in the way first.

```sh
cd ~
git init -b main
git config core.worktree "$HOME"
git remote add origin https://github.com/kris10ansn/.config
git fetch
git switch main
echo "gitdir: $HOME/.git" | tee .config/.git .local/bin/.git
echo 'ZDOTDIR="$HOME/.config/zsh"' > .zshenv
systemctl --user enable --now vm-running-tray
```
