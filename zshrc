function has {
  if type "${1}" > /dev/null; then
    return 0
  else
    return 1
  fi
}

function is {
  if [[ "$(echo $(uname) | tr '[:upper:]' '[:lower:]')" == "${1}" ]]; then
    return 0
  else
    return 1
  fi
}

# ------------------------------------------------------------------------------
# Terminal
# ------------------------------------------------------------------------------

TERM=xterm-256color

setopt prompt_subst
PROMPT='%{%F{green}%}%n%{%F{yellow}%}@%{%F{cyan}%}%m %{%F{blue}%}%c$(git_prompt) $%{%F{none}%} '

HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000

setopt appendhistory
setopt incappendhistory
setopt sharehistory

bindkey -v
bindkey -v '^?' backward-delete-char

autoload edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
if is darwin; then
  bindkey '\e[A' up-line-or-beginning-search
  bindkey '\e[B' down-line-or-beginning-search
else
  bindkey '^[OA' up-line-or-beginning-search
  bindkey '^[OB' down-line-or-beginning-search
fi

zstyle :completion::complete:-command-:: tag-order local-directories -

autoload -U compinit
compinit

if has tmux; then
  alias x='tmux attach || tmux new'
fi

export LANG="en_US.UTF-8"
export LC_COLLATE="en_US.UTF-8"
export LC_CTYPE="en_US.UTF-8"
export LC_MESSAGES="en_US.UTF-8"
export LC_MONETARY="en_US.UTF-8"
export LC_NUMERIC="en_US.UTF-8"
export LC_TIME="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# ------------------------------------------------------------------------------
# Editor
# ------------------------------------------------------------------------------

if has nvim; then
  export EDITOR=nvim
  export VISUAL=nvim
  export NEOVIDE_FORK=1
  export NEOVIDE_TABS=0
else
  export EDITOR=vim
  export VISUAL=vim
fi

if is darwin && has neovide; then
  alias v=neovide
elif has nvim; then
  alias v=nvim
elif is darwin && has mvim; then
  alias v=mvim
else
  alias v=vim
fi

# ------------------------------------------------------------------------------
# Versioning
# ------------------------------------------------------------------------------

compdef -d git

function git_prompt {
  if has git; then
    branch=$(git symbolic-ref HEAD 2> /dev/null | cut -d'/' -f3)
    if [ ! -z "${branch}" ]; then
      echo " [${branch}]"
    fi
  fi
}

if has git; then
  alias g=git
  alias ga='git add'
  alias gap='git add --patch'
  alias gb='git branch'
  alias gc='git commit'
  alias gca='git commit --amend'
  alias gco='git checkout'
  alias gd='git diff'
  alias gds='git diff --staged'
  alias gg='git grep --line-number'
  alias gl='git log'
  alias gp='git push'
  alias gpl='git pull'
  alias gs='git status'
fi

if has git; then
  function git-branch-prune {
    git branch | egrep -v "(^\*|main|staging)" | xargs git branch -D \
      && git remote prune origin
  }
  alias gbp=git-branch-prune

  function git-branch-merge {
    local base=${1}
    local head
    head=$(git rev-parse --abbrev-ref HEAD)
    git checkout "${base}" \
      && git merge "${head}" \
      && git-branch-prune
  }
  alias gmm='git-branch-merge main'
  alias gms='git-branch-merge staging'
fi

if has git && has grepdiff; then
  function git-add-patch-regular-expression {
    git diff -U0 $2 \
      | grepdiff -E $1 --output-matching=hunk \
      | git apply --cached --unidiff-zero
  }
  alias gar=git-add-patch-regular-expression
fi

# ------------------------------------------------------------------------------
# Programming
# ------------------------------------------------------------------------------

if has cargo; then
  alias c=cargo
  alias cob='cargo +nightly bench --all-features'
  alias cod='cargo doc --all-features --no-deps --open'
  alias cof='cargo fmt'
  alias col='cargo clippy --all-features --all-targets'
  alias cot='cargo test --all-features -- --include-ignored'
  alias cou='cargo update'

  export CARGO_NET_GIT_FETCH_WITH_CLI=true
fi

if has docker; then
  alias d=docker
  function run {
    docker run \
      --rm \
      --user "$(id -u):$(id -g)" \
      --volume "${PWD}:/workspace" \
      --workdir /workspace \
      "$@"
  }
fi

if has make; then
  alias m=make
fi

if has kubectl; then
  alias k=kubectl
fi

if has terraform; then
  alias t=terraform
fi

# ------------------------------------------------------------------------------
# Other
# ------------------------------------------------------------------------------

if has brew; then
  alias bu='brew update && brew upgrade && brew cleanup'
fi

if is linux; then
  export LS_COLORS='di=35:ln=36:so=32:pi=33:ex=31:bd=34:cd=34:su=0:sg=0:tw=0:ow=0:'
  alias ls='ls --color=auto'
fi

if is darwin; then
  export CLICOLOR=1
  export LSCOLORS=fxgxcxdxbxegedabagacad
  alias ls='ls -G'
fi

if has ag; then
  alias agc='ag -A1 -B1'
fi

alias grep='grep --color=auto'
