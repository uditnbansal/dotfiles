#!/usr/bin/env zsh

#################### Rust / Cargo ####################
[ -f "${HOME}/.cargo/env" ] && source "${HOME}/.cargo/env"


#################### starship ####################
# https://starship.rs/

command -v starship &>/dev/null && eval "$(starship init zsh)"


#################### zoxide ####################

command -v zoxide &>/dev/null && eval "$(zoxide init zsh)"


#################### fzf ####################

[ -d "${HOME}/.local/third-party/fzf/bin" ] && export PATH="${HOME}/.local/third-party/fzf/bin:${PATH}"

_fzf_compgen_path() {
  if command -v fd &>/dev/null; then
    fd --hidden --follow --exclude ".git" . "$1"
  else
    find "$1" -path '*/.git' -prune -o -print 2>/dev/null
  fi
}

_fzf_compgen_dir() {
  if command -v fd &>/dev/null; then
    fd --type d --hidden --follow --exclude ".git" . "$1"
  else
    find "$1" -type d -path '*/.git' -prune -o -type d -print 2>/dev/null
  fi
}

_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
  cd) fzf --preview 'tree -C {} 2>/dev/null | head -200 || ls -la {}' "$@" ;;
  export | unset) fzf --preview "eval 'echo \$'{}" "$@" ;;
  ssh) fzf --preview 'dig {}' "$@" ;;
  *)
    if command -v bat &>/dev/null; then
      fzf --preview 'bat -n --color=always {}' "$@"
    else
      fzf --preview 'head -200 {}' "$@"
    fi
    ;;
  esac
}

if command -v fzf &>/dev/null; then
  source <(fzf --zsh)
fi

[ -f "${DOTFILES}/shell/bash/fzf-git.sh" ] && source "${DOTFILES}/shell/bash/fzf-git.sh"


#################### nvm ####################

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
