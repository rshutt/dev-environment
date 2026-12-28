# Shared interactive settings for macOS and Fedora WSL.
typeset +x FPATH
typeset -U fpath

[[ -n $TMUX ]] && export FZF_TMUX=1

ZVM_INIT_MODE=sourcing
ZVM_VI_EDITOR=nvim

ZSH_TMUX_AUTOSTART=false

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

ZSH_THEME=""

COMPLETION_WAITING_DOTS="true"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-vi-mode
  bundler
  dotenv
  jsontools
  node
  pip
  web-search
  colored-man-pages
  colorize
  common-aliases
  copyfile
  kubectl
  fasd
  tmux
  gh
  gpg-agent
  helm
  kubectx
  pep8
  pylint
  pip
  pre-commit
  pylint
  golang
  ssh
  virtualenv
  ansible
  web-search
  fzf
  aws
)

typeset -U plugins
if [[ $OSTYPE == darwin* ]]; then
  plugins+=(macos brew)
  for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $brew_bin ]]; then
      eval "$("$brew_bin" shellenv)"
      break
    fi
  done
  unset brew_bin
fi
typeset -U path
export GOPATH="${GOPATH:-$HOME/go-workspace}"
export GOBIN="${GOBIN:-$GOPATH/bin}"
path=("$HOME/.local/bin" "$HOME/bin" "$HOME/.krew/bin" "$GOBIN" $path)

local_config="${XDG_CONFIG_HOME:-$HOME/.config}/nvim-dev-terminal/zsh.local.zsh"
[[ ! -r $local_config ]] || source "$local_config"
unset local_config

if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  available_plugins=()
  for plugin in $plugins; do
    if [[ -d $ZSH/plugins/$plugin || -d ${ZSH_CUSTOM:-$ZSH/custom}/plugins/$plugin ]]; then
      available_plugins+=("$plugin")
    fi
  done
  plugins=("${available_plugins[@]}")
  unset available_plugins plugin
  ZSH_CACHE_DIR="${NVIM_DEV_TERMINAL_STATE:-${XDG_CACHE_HOME:-$HOME/.cache}}/oh-my-zsh"
  source "$ZSH/oh-my-zsh.sh"
fi

export EDITOR='nvim'

alias vim="nvim"
alias vi="nvim"

export CLICOLOR=1
export LSCOLORS=gxBxhxDxfxhxhxhxhxcxcx
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'
export GROFF_NO_SGR=1

alias keygrip='gpg -K --with-keygrip'

type -f sensuctl >/dev/null 2>&1 && source <(sensuctl completion zsh)

type -f stern >/dev/null 2>&1 && source <(stern --completion zsh)

type -f vault-kv-search >/dev/null 2>&1 && source <(vault-kv-search completion zsh)

type -f astro >/dev/null 2>&1 && source <(astro completion zsh)

source "${${(%):-%x}:A:h}/promptline.zsh"

function edit-command-line-inplace() {
  if [[ $CONTEXT != start ]]; then
    if (( ! ${+widgets[edit-command-line]} )); then
      autoload -Uz edit-command-line
      zle -N edit-command-line
    fi
    zle edit-command-line
    return
  fi
  () {
    emulate -L zsh -o nomultibyte
    local editor=("${(@Q)${(z)${VISUAL:-${EDITOR:-vi}}}}")
    case $editor in
      (*vim*)
        "${(@)editor}" -c "normal! $(($#LBUFFER + 1))go" -- $1
      ;;
      (*emacs*)
        local lines=("${(@f)LBUFFER}")
        "${(@)editor}" +${#lines}:$((${#lines[-1]} + 1)) $1
      ;;
      (*)
        "${(@)editor}" $1
      ;;
    esac
    BUFFER=$(<$1)
    CURSOR=$#BUFFER
  } =(<<<"$BUFFER") </dev/tty
}

bindkey -v
zle -N edit-command-line-inplace
bindkey -M vicmd '^F' edit-command-line-inplace
(( ! $+commands[zoxide] )) || eval "$(zoxide init zsh)"
fzf_git="${ZSH_CUSTOM:-$ZSH/custom}/plugins/fzf-git.sh/fzf-git.sh"
[[ ! -r $fzf_git ]] || source "$fzf_git"
unset fzf_git

HISTFILE="${NVIM_DEV_TERMINAL_STATE:-$HOME}/.zhistory"
SAVEHIST="10000"
HISTSIZE=12000
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

alias journalctl_date="date +\"%Y-%m-%d %H:%M:%S\""
alias config='git --git-dir=$HOME/.cfg/ --work-tree=$HOME'
