#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"
PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"

info() { printf "==> %s\n" "$*"; }
warn() { printf "WARN: %s\n" "$*" >&2; }
err()  { printf "ERR: %s\n" "$*" >&2; }

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    err "Required command not found: $1"
    exit 1
  fi
}

install_homebrew() {
  if [[ "${SKIP_HOMEBREW:-0}" == "1" ]]; then
    info "Skipping Homebrew install (SKIP_HOMEBREW=1)"
    return
  fi

  if command -v brew >/dev/null 2>&1; then
    info "Homebrew already installed"
    return
  fi

  if [[ "$OSTYPE" != darwin* ]]; then
    warn "Skipping Homebrew install: non-macOS host"
    return
  fi

  require_cmd curl

  if [[ -t 0 && "${NONINTERACTIVE:-0}" != "1" ]]; then
    printf "Install Homebrew from https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh? [y/N] "
    read -r reply
    if [[ ! "$reply" =~ ^[Yy]$ ]]; then
      warn "Skipping Homebrew install at user request"
      return
    fi
  fi

  info "Downloading Homebrew installer"
  local tmp_installer
  tmp_installer="$(mktemp "${TMPDIR:-/tmp}/homebrew-install.XXXXXX.sh")"
  trap 'rm -f "${tmp_installer:-}"' RETURN

  curl -fsSL --proto '=https' --tlsv1.2 \
    "https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh" \
    -o "$tmp_installer"

  info "Running Homebrew installer"
  /bin/bash "$tmp_installer"
}

install_oh_my_zsh() {
  if [[ ! -d "$ZSH_DIR" ]]; then
    info "Installing Oh My Zsh"
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$ZSH_DIR"
  else
    info "Oh My Zsh already installed"
  fi

  mkdir -p "$ZSH_CUSTOM_DIR/themes" "$ZSH_CUSTOM_DIR/plugins"

  if [[ ! -d "$ZSH_CUSTOM_DIR/themes/powerlevel10k" ]]; then
    info "Installing powerlevel10k theme"
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
      "$ZSH_CUSTOM_DIR/themes/powerlevel10k"
  fi

  local plugin
  for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [[ ! -d "$ZSH_CUSTOM_DIR/plugins/$plugin" ]]; then
      info "Installing Oh My Zsh plugin: $plugin"
      git clone --depth=1 "https://github.com/zsh-users/$plugin.git" \
        "$ZSH_CUSTOM_DIR/plugins/$plugin"
    fi
  done
}

install_pyenv_stack() {
  export PYENV_ROOT

  if [[ ! -d "$PYENV_ROOT" ]]; then
    info "Installing pyenv"
    git clone --depth=1 https://github.com/pyenv/pyenv.git "$PYENV_ROOT"
  else
    info "pyenv already installed"
  fi

  mkdir -p "$PYENV_ROOT/plugins"

  local repo
  for repo in pyenv-update pyenv-virtualenv pyenv-virtualenvwrapper; do
    if [[ ! -d "$PYENV_ROOT/plugins/$repo" ]]; then
      info "Installing $repo"
      git clone --depth=1 "https://github.com/pyenv/$repo.git" \
        "$PYENV_ROOT/plugins/$repo"
    fi
  done
}

run_optional_hooks() {
  if [[ "$OSTYPE" == darwin* && -x "$DOTFILES_DIR/scripts/macos-defaults.sh" ]]; then
    info "Applying macOS defaults"
    "$DOTFILES_DIR/scripts/macos-defaults.sh"
  fi

  if [[ -x "$DOTFILES_DIR/scripts/sync-vscode-extensions.sh" ]]; then
    info "Syncing VS Code extensions"
    "$DOTFILES_DIR/scripts/sync-vscode-extensions.sh" export
  fi
}

main() {
  info "Running bootstrap"
  require_cmd git
  install_homebrew
  install_oh_my_zsh
  install_pyenv_stack
  run_optional_hooks
  info "Bootstrap complete"
}

main "$@"
