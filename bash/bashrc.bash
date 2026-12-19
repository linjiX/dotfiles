#!/bin/bash
#############################################################################
#  https://github.com/linjiX/dotfiles                                       #
#   _  _          _  _ __  __    __   _         _     __  _  _              #
#  | |(_) _ __   (_)(_)\ \/ /   / /__| |  ___  | |_  / _|(_)| |  ___  ___   #
#  | || || '_ \  | || | \  /   / // _` | / _ \ | __|| |_ | || | / _ \/ __|  #
#  | || || | | | | || | /  \  / /| (_| || (_) || |_ |  _|| || ||  __/\__ \  #
#  |_||_||_| |_|_/ ||_|/_/\_\/_/  \__,_| \___/  \__||_|  |_||_| \___||___/  #
#              |__/                                                         #
#                                                                           #
#############################################################################

# shellcheck source=/dev/null
true

DOTFILES="$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")"
export DOTFILES

export HISTCONTROL=ignoreboth
export HISTSIZE=10000
export VISUAL=nvim
export MANPAGER='nvim +Man!'

_UNAME=$(uname)

# MacOS
##################################################################################################
if [ "$_UNAME" == Darwin ]; then
    export HOMEBREW_BOTTLE_DOMAIN=https://mirrors.ustc.edu.cn/homebrew-bottles
    export HOMEBREW_NO_ASK=1 # skip the confirmation prompt of `brew upgrade`
fi

# Homebrew
##################################################################################################
# `brew shellenv` exports HOMEBREW_PREFIX, which the sections below rely on.
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# bash_completion
##################################################################################################
# Linux distributions load the system bash-completion from their default ~/.bashrc, so only
# Homebrew's completions need to be loaded here.
if [ -n "${HOMEBREW_PREFIX-}" ]; then
    if [ -r "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" ]; then
        source "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"
    else
        # Without the bash-completion package, load the completions that Homebrew formulae
        # (git, gh, ...) install directly.
        for _completion in "$HOMEBREW_PREFIX/etc/bash_completion.d/"*; do
            [ -r "$_completion" ] && source "$_completion"
        done
        unset _completion
    fi
fi

# fzf
##################################################################################################
eval "$(fzf --bash)"
_FZF_GIT_COMMAND='git ls-files --cached --others --exclude-standard'
_FZF_RG_COMMAND="rg --files --color=never --hidden --glob '!.git/' --glob '!*.swp'"

export FZF_CTRL_T_COMMAND="($_FZF_GIT_COMMAND || $_FZF_RG_COMMAND) 2> /dev/null"

# bind
##################################################################################################
if [ "$_UNAME" == Darwin ]; then
    stty werase undef
    stty discard undef
fi
bind '\C-w:unix-filename-rubout'

# alias
##################################################################################################
if [ "$_UNAME" == Darwin ]; then
    alias tree='tree -C'
    alias ls='ls -G'
    alias ll='ls -alFG'
    alias la='ls -AG'
    alias l='ls -CFG'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'

    alias n='cd ~/Desktop/nfs/'
    alias C='cd ~/Library/Caches/'
else
    alias n='cd /mnt/nfs/'
    alias C='cd ~/.cache/'
fi

alias nvi='nvim'
alias t='tmux'

alias c='cd ~/.config/'
alias d='cd "$DOTFILES"'
alias v='cd ~/.config/nvim/'
alias w='cd ~/workspace/'
alias g='cd ~/workspace/github/'
alias h='cd ~/workspace/hit/'
alias o='cd ~/workspace/office/'
alias e='cd ~/workspace/engineer/'
alias D='cd ~/Downloads/'
alias S='cd ~/.local/share/'

alias root='cd $(git rev-parse --show-toplevel)'

# pip
##################################################################################################
_pip_completion() {
    # shellcheck disable=SC2207
    COMPREPLY=($(COMP_WORDS="${COMP_WORDS[*]}" \
        COMP_CWORD=$COMP_CWORD \
        PIP_AUTO_COMPLETE=1 $1 2>/dev/null))
}
complete -o default -F _pip_completion pip pip3

# pyenv
##################################################################################################
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

if command -v pyenv &>/dev/null; then
    eval "$(pyenv init -)"
    eval "$(pyenv virtualenv-init -)"
fi

# nvm
##################################################################################################
export NVM_DIR="$HOME/.nvm"
[ -s "/usr/local/opt/nvm/nvm.sh" ] && \. "/usr/local/opt/nvm/nvm.sh"                                       # This loads nvm
[ -s "/usr/local/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/usr/local/opt/nvm/etc/bash_completion.d/nvm" # This loads nvm bash_completion

# docker
##################################################################################################
_DOCKER_PRE='docker run -it --rm -v ~/workspace:/home/linji/workspace --detach-keys="ctrl-s" '
_DOCKER_XENIAL='-h xenial linjixue/ubuntu:16.04'
_DOCKER_FOCAL='-h focal linjixue/ubuntu:20.04'
# shellcheck disable=SC2139
alias xenial="$_DOCKER_PRE$_DOCKER_XENIAL"
# shellcheck disable=SC2139
alias focal="$_DOCKER_PRE$_DOCKER_FOCAL"

if [ "$_UNAME" == Darwin ]; then
    if [ -r /Applications/Docker.app/Contents/Resources/etc/docker.bash-completion ]; then
        _docker() {
            source /Applications/Docker.app/Contents/Resources/etc/docker.bash-completion
        }
        complete -F _docker docker
    fi

    if [ -r /Applications/Docker.app/Contents/Resources/etc/docker-compose.bash-completion ]; then
        _docker_compose() {
            source /Applications/Docker.app/Contents/Resources/etc/docker-compose.bash-completion
        }
        complete -F _docker_compose docker-compose
    fi
fi

# git
##################################################################################################
source "$DOTFILES/bash/git.bash"

# git review
##################################################################################################
source "$DOTFILES/git/git-review-completion.sh"

# PATH
##################################################################################################
if [ "$_UNAME" == Darwin ]; then
    export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
fi
export PATH="$DOTFILES/bin:$PATH"

# Remove duplicate items in $PATH
PATH="$(echo -n "$PATH" | awk -v RS=: '!(a[$0]++) {printf("%s%s", sep, $0); sep=RS}')"

# Starship
export STARSHIP_CONFIG="$DOTFILES/starship/starship.toml"
eval "$(starship init bash)"
