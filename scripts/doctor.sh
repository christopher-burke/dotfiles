#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"
PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
FAIL=0

ok()   { printf "[OK]   %s\n" "$*"; }
warn() { printf "[WARN] %s\n" "$*"; }
err()  { printf "[ERR]  %s\n" "$*"; FAIL=1; }

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

check_cmd() {
  local c="$1"
  if has_cmd "$c"; then ok "command found: $c"; else err "missing command: $c"; fi
}

check_file() {
  local f="$1"
  if [[ -r "$f" ]]; then ok "readable: $f"; else err "missing or unreadable: $f"; fi
}

check_link() {
  local link_path="$1"
  local expected_target="$2"

  if [[ ! -L "$link_path" ]]; then
    warn "not a symlink: $link_path"
    return
  fi

  local actual_target
  actual_target="$(readlink "$link_path")"
  if [[ "$actual_target" == "$expected_target" ]]; then
    ok "symlink: $link_path -> $actual_target"
  elif [[ -e "$link_path" ]]; then
    warn "symlink points elsewhere: $link_path -> $actual_target (expected $expected_target)"
  else
    err "broken symlink: $link_path -> $actual_target"
  fi
}

check_syntax() {
  local script
  for script in "$DOTFILES_DIR/install" "$DOTFILES_DIR/scripts/bootstrap.sh" "$DOTFILES_DIR/scripts/doctor.sh"; do
    if [[ -r "$script" ]]; then
      if bash -n "$script"; then
        ok "bash syntax valid: $script"
      else
        err "bash syntax error: $script"
      fi
    fi
  done

  if has_cmd zsh; then
    local zfile
    for zfile in \
      "$DOTFILES_DIR/.zshrc" \
      "$DOTFILES_DIR/.zprofile" \
      "$DOTFILES_DIR/zsh/env/base.zsh" \
      "$DOTFILES_DIR/zsh/env/darwin.zsh" \
      "$DOTFILES_DIR/zsh/env/linux.zsh" \
      "$DOTFILES_DIR/zsh/aliases/base.zsh" \
      "$DOTFILES_DIR/zsh/functions/base.zsh" \
      "$DOTFILES_DIR/zsh/tools/python.zsh" \
      "$DOTFILES_DIR/zsh/prompt/p10k.zsh"
    do
      if [[ -r "$zfile" ]]; then
        if zsh -n "$zfile"; then
          ok "zsh syntax valid: $zfile"
        else
          err "zsh syntax error: $zfile"
        fi
      fi
    done
  fi
}

check_local_secrets_untracked() {
  if [[ -d "$DOTFILES_DIR/.git" ]]; then
    if git -C "$DOTFILES_DIR" ls-files --error-unmatch zsh/local/machine.zsh >/dev/null 2>&1; then
      err "zsh/local/machine.zsh is tracked by git; untrack it immediately"
    else
      ok "zsh/local/machine.zsh is not tracked by git"
    fi
  fi
}

main() {
  echo "Dotfiles doctor"
  echo

  check_cmd zsh
  check_cmd git
  if [[ "$OSTYPE" == darwin* ]]; then
    check_cmd brew
  fi

  check_file "$DOTFILES_DIR/.zshrc"
  check_file "$DOTFILES_DIR/.zprofile"
  check_file "$DOTFILES_DIR/install.conf.yaml"
  check_file "$DOTFILES_DIR/scripts/bootstrap.sh"

  check_link "$HOME/.zshrc" "$DOTFILES_DIR/.zshrc"
  check_link "$HOME/.zprofile" "$DOTFILES_DIR/.zprofile"
  check_link "$HOME/.p10k.zsh" "$DOTFILES_DIR/.p10k.zsh"
  check_link "$HOME/.gitconfig" "$DOTFILES_DIR/.gitconfig"
  check_link "$HOME/.gitignore.global" "$DOTFILES_DIR/.gitignore.global"

  if [[ -r "$ZSH_DIR/oh-my-zsh.sh" ]]; then
    ok "Oh My Zsh installed: $ZSH_DIR"
  else
    warn "Oh My Zsh not installed at $ZSH_DIR (run bootstrap)"
  fi

  if [[ -d "$ZSH_CUSTOM_DIR/themes/powerlevel10k" ]]; then
    ok "powerlevel10k theme installed"
  else
    warn "powerlevel10k theme missing in $ZSH_CUSTOM_DIR/themes (run bootstrap)"
  fi

  local plugin
  for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [[ -d "$ZSH_CUSTOM_DIR/plugins/$plugin" ]]; then
      ok "Oh My Zsh plugin installed: $plugin"
    else
      warn "Oh My Zsh plugin missing: $plugin (run bootstrap)"
    fi
  done

  if has_cmd pyenv || [[ -x "$PYENV_ROOT/bin/pyenv" ]]; then
    ok "pyenv is available"
  else
    warn "pyenv not available (run bootstrap)"
  fi

  check_syntax
  check_local_secrets_untracked

  if [[ $FAIL -ne 0 ]]; then
    echo
    err "doctor found issues"
    exit 1
  fi

  echo
  ok "doctor passed"
}

main "$@"
