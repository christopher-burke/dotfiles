# zsh/env/darwin.zsh
# macOS-specific defaults for interactive shells.
alias ls='ls -G'
alias afk="pmset displaysleepnow"
alias flush_dns="sudo killall -HUP mDNSResponder"
alias cleanup="find . -type f -name '*.DS_Store' -ls -delete"

# Homebrew path bootstrap (Apple Silicon + Intel).
if [[ -d /opt/homebrew/bin ]]; then
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
elif [[ -d /usr/local/bin ]]; then
  path=(/usr/local/bin /usr/local/sbin $path)
fi
export PATH
