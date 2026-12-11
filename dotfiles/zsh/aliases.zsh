# zsh/aliases.zsh - aliases for Git, Docker, dev workflow

# Quality-of-life shortcuts
alias ll="ls -alF"
alias la="ls -A"
alias l="ls -CF"

# Git helpers
alias gs="git status"
alias ga="git add"
alias gc="git commit -m"
alias gp="git push"
alias gl="git log --oneline --decorate --graph"

# Docker helpers
alias dps="docker ps"
alias dimg="docker images"

# Test helper
alias t="pytest -q"

# Misc
alias c="clear"
alias v="vim"
