# dotfiles

Modular Zsh and developer environment dotfiles for macOS and Linux, managed with [Dotbot](https://github.com/anishathalye/dotbot).

## Architecture

The shell configuration is split into focused modules loaded by [`.zshrc`](.zshrc) in a deterministic order with fast startup (no installs, updates, or network calls on shell init):

```text
.
├── .gitconfig               # Global Git configuration
├── .gitignore.global        # Global Git ignore rules
├── .p10k.zsh                # Powerlevel10k prompt configuration
├── .zprofile                # Login shell profile (pyenv path init)
├── .zshrc                   # Modular Zsh entrypoint
├── install                  # Dotbot installer entrypoint
├── install.conf.yaml        # Symlink, directory, and bootstrap manifest
├── dotbot/                  # Dotbot git submodule
├── scripts/
│   ├── bootstrap.sh         # One-time setup (Homebrew on macOS, pyenv stack)
│   └── doctor.sh            # Environment and symlink health check
└── zsh/
    ├── aliases/
    │   └── base.zsh         # Common ls and git aliases
    ├── env/
    │   ├── base.zsh         # Shared editor, pager, and PATH setup
    │   ├── darwin.zsh       # macOS aliases and Homebrew PATH
    │   └── linux.zsh        # Linux-specific shell defaults
    ├── functions/
    │   └── base.zsh         # Helper functions (pyignore, pyclearcache, dot_update)
    ├── local/
    │   └── machine.zsh.example  # Template for untracked machine-local overrides
    ├── prompt/
    │   └── p10k.zsh         # Sources ~/.p10k.zsh
    └── tools/
        └── python.zsh       # pyenv and virtualenvwrapper initialization
```

> **Note:** Legacy files `.macos`, `.pdbrc`, and `.pythonrc` remain in the repository root for reference but are not currently linked by `install.conf.yaml`.

## Prerequisites

- `git` and `zsh`
- [Oh My Zsh](https://ohmyz.sh/) installed at `~/.oh-my-zsh` with:
  - Theme: [`powerlevel10k`](https://github.com/romkatv/powerlevel10k)
  - Plugins: [`zsh-autosuggestions`](https://github.com/zsh-users/zsh-autosuggestions), [`zsh-syntax-highlighting`](https://github.com/zsh-users/zsh-syntax-highlighting)

## Installation

Clone the repository into `~/.dotfiles` with submodules and run the installer:

```zsh
git clone --recursive https://github.com/christopher-burke/dotfiles ~/.dotfiles
cd ~/.dotfiles
./install
```

### What `./install` does

1. Initializes/updates the `dotbot` submodule.
2. Creates standard directories (`~/bin`, `~/.config`, `~/.cache`, `~/.local/share`) and cleans broken symlinks in `~`.
3. Symlinks `.zshrc`, `.zprofile`, `.p10k.zsh`, `.gitconfig`, and `.gitignore.global` into `$HOME`.
4. Runs `scripts/bootstrap.sh` to install Homebrew (macOS) and the `pyenv` stack (`pyenv`, `pyenv-update`, `pyenv-virtualenv`, `pyenv-virtualenvwrapper`).
5. Runs `scripts/doctor.sh` to validate required commands, files, and symlinks.

## Machine-Local Overrides

For host-specific settings or credentials (e.g., `GIT_AUTHOR_EMAIL`, `AWS_PROFILE`, `KUBECONFIG`), copy the template file:

```zsh
cp ~/.dotfiles/zsh/local/machine.zsh.example ~/.dotfiles/zsh/local/machine.zsh
```

`zsh/local/machine.zsh` is sourced last by `.zshrc` and ignored by `.gitignore` so machine-specific values stay untracked.

## Maintenance & Verification

- **Health check:** Run `./scripts/doctor.sh` to verify commands, config files, and symlinks.
- **Manual updates (macOS):** Run `dot_update` in Zsh to check macOS software updates and upgrade Homebrew packages/casks.

## License

[MIT](LICENSE)
