# Homebrew completions & PATH (before compinit)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
fi

# Completion system
autoload -Uz compinit
mkdir -p "${HOME}/.cache"
compinit -u -d "${HOME}/.cache/zcompdump"
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# vi mode
bindkey -v

# Use vim keys in tab complete menu
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -v '^?' backward-delete-char
bindkey -M viins '^L' clear-screen
bindkey -M vicmd '^L' clear-screen
bindkey -M viins '^W' backward-kill-word

# Navigation & globbing (matching bash options.sh)
setopt AUTO_CD
setopt CDABLE_VARS
setopt NO_CASE_GLOB

# Saner history configuration - up arrow shows last command in current shell
HISTFILE="${HOME}/.cache/zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt noincappendhistory
setopt nosharehistory

# zsh autocompletion map ^E to accept autocomplete
bindkey -M viins '^E' end-of-line
