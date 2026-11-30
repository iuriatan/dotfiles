# Dotfiles 2

zsh-based CLI setup for macOS (Homebrew) and Linux (pacman/yay), with optional Nix/devenv.
Specification: [spec/README.md](spec/README.md).

## Install

```sh
git clone git@github.com:iuriatan/dotfiles.git ~/.dotfiles && ~/.dotfiles/deploy
```

`deploy` asks for `DOTFILES_DIR` and `ANTHROPIC_KEY` (saved to the git-ignored
`$DOTFILES_DIR/.env`), links `DOTFILES_DIR` to the checkout it runs from when they differ,
lets you pick dependencies, backs up existing dotfiles to `~/.dotfiles_backup/<timestamp>/`
and symlinks the files below. `dotfiles update` pulls from the checkout's own git remote.

| repo                     | home                       |
|--------------------------|----------------------------|
| `config_files/zprofile`  | `~/.zprofile`              |
| `config_files/zshrc`     | `~/.zshrc`                 |
| `config_files/vimrc`     | `~/.vimrc` and `~/.config/nvim/init.vim` |
| `config_files/tigrc`     | `~/.tigrc`                 |
| `config_files/CLAUDE.md` | `~/.claude/CLAUDE.md`      |
| `bin/dotfiles`           | `~/.local/bin/dotfiles`    |

## Usage

```sh
dotfiles update   # git pull, check/repair symlinks, rebuild PS1
dotfiles deps     # install missing system_tools / user_tools
dotfiles ps1      # rebuild the prompt from ps1.spec
dotfiles link     # check/repair symlinks only
```

- **Prompt**: list modules in `ps1.spec` as `<module>[:r;g;b]`; modules live in `ps1_modules/`.
- **Functions** (`functions/`, one per file): `randpass`, `timer`, `llm`, `proxy_on`/`proxy_off`,
  `exportenv`, `setcommitdate`.
- **Tools**: `system_tools` (required by dotfiles) and `user_tools` (yours). Line format:
  `<name> [bin:<binary>|-] [brew:<pkg>|-] [pacman:<pkg>|-] [yay:<pkg>] [nix:<pkg>|-] [optional]`.
  Set `DOTFILES_PM=nix` to force Nix.
- **Local overrides** (not versioned): `~/.zprofile.local`, `~/.zshrc.local`.
- **llm**: `LLM_MODEL` (default `claude-opus-5-5`), `LLM_EFFORT` (default `low`).
