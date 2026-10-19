# .bashrc

#################
# Basic config
#################

## Prompt
# Define colors (ir_black palette, 24-bit truecolor)
BLUE="\[\033[38;2;150;203;254m\]"   # ir_black blue   #96CBFE (keywords)
GREEN="\[\033[38;2;168;255;96m\]"   # ir_black green  #A8FF60 (strings)
YELLOW="\[\033[38;2;255;255;182m\]" # ir_black yellow #FFFFB6 (types)
NC="\[\033[0m\]" # No Color
# The PS1 prompt variable: user@host=blue, path=green (brightest, scanned most), branch=yellow
PS1="${BLUE}\u@\h${NC}:${GREEN}\w${YELLOW}\$(parse_git_branch)${NC}\n❯ "

## Exporting
# Less settings
export LESS="-JMQRSi"
# History settings
export HISTSIZE=-1         # Unlimited commands in memory per session
export HISTFILESIZE=-1     # Unlimited commands in the history file
export HISTTIMEFORMAT="%d/%m/%y %T " # Timestamp format
# Synchronize history across multiple sessions (e.g., tmux, multiple tabs); Set the cursor to steady bar (|) cursor
export PROMPT_COMMAND='history -a; history -c; history -r;echo -ne "\e[6 q"'
# Locale for proper Unicode/UTF-8 support
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
# Get colors in terminal
export CLICOLOR=1
# Set default editor
export EDITOR=nvim
# Set default terminal color
export TERM=xterm-256color

## shopt
# spelling
shopt -s nocaseglob # ignore case when matching
shopt -s cdspell # fix common spelling mistakes
# autocd
shopt -s autocd
# Append to history file, don't overwrite; for tmux
shopt -s histappend        

## Source
# Git autocomplete
source /usr/share/bash-completion/completions/git
# Aws
complete -C '/usr/local/bin/aws_completer' aws
# Load environment variables from ~/.env
envsource() {
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ ! "$line" =~ ^# && -n "$line" ]]; then
      export "${line%%=*}"="${line#*=}"
    fi
  done < "$1"
}
[ -f ~/.env ] && envsource ~/.env
# Auto-authenticate gh CLI if GH_TOKEN is set but gh isn't logged in
if [ -n "$GH_TOKEN" ] && ! gh auth status &>/dev/null; then
  echo "$GH_TOKEN" | gh auth login --with-token 2>/dev/null
fi

## Bind
# Load inputrc
bind -f ~/dotfiles/bash/.inputrc

## Eval
# fzf key bindings + completion (Ctrl-R, Ctrl-T, Alt-C)
if command -v fzf >/dev/null 2>&1 && fzf --bash >/dev/null 2>&1; then
  eval "$(fzf --bash)"
else
  [ -f ~/.fzf.bash ] && source ~/.fzf.bash
fi

# Project scaffolds
[ -f "$HOME/dotfiles/scaffolds/sp.sh" ] && source "$HOME/dotfiles/scaffolds/sp.sh"

#################
# Custom commands
#################

# go to root of project in git dir; https://blog.meain.io/2023/navigating-around-in-shell/
r () {
cd "$(git rev-parse --show-toplevel 2>/dev/null)"
}

# tmp dir; https://blog.meain.io/2023/navigating-around-in-shell/
tmp () {
[ "$1" = "view" ] && cd /tmp/workspaces && cd $(ls -t | fzf --preview 'ls -A {}') && return 0
r="/tmp/workspaces/$(xxd -l3 -ps /dev/urandom)"
mkdir -p -p "$r" && pushd "$r"
}

# Claude yolo
c() {
  # 1. Environment variables to set just for the `claude` invocation
  local -a env_vars=(
    ENABLE_BACKGROUND_TASKS=true
    FORCE_AUTO_BACKGROUND_TASKS=true
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=true
    CLAUDE_CODE_ENABLE_UNIFIED_READ_TOOL=true
    IS_SANDBOX=1
  )

  # 2. Collect extra CLI flags for `claude`
  local -a claude_args=(--dangerously-skip-permissions)

  case "$1" in
    -r)   claude_args+=(--resume); shift ;;
    -rf)  claude_args+=(--resume --fork-session); shift ;;
    -co)  claude_args+=(--continue); shift ;;
  esac

  # 3. Run `claude` with env vars and any remaining args
  env "${env_vars[@]}" claude "${claude_args[@]}" "$@"
}

# Function to get git branch and status
parse_git_branch() {
  git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/ (\1)/'
}

#################
# Aliases
#################

# General aliases
# GNU ls needs --color=auto; BSD ls (macOS) reads CLICOLOR instead
if ls --color=auto -d . >/dev/null 2>&1; then
  alias ls='ls --color=auto'
fi
alias l='ls -lah'
alias clear="clear -x"
alias x="exit"
# last opened file
alias la='nvim "$(ls -tu --time=atime | head -n1)"'

# Tmux aliases
alias t=tmux
alias ta="tmux attach"

# Git aliases + completions
alias gwa="git worktree add"
alias gwr="git worktree remove"
alias gwl="git worktree list"
alias gw="git worktree"
__git_complete gw _git_worktree
alias gst="git stash"
__git_complete gst _git_stash
alias gstl="git stash list"
alias gsa="git stash apply"
alias gs="git status"
__git_complete gs _git_status
alias gr="git restore"
__git_complete gr _git_restore
alias grs="git restore --staged"
alias grbc="git rebase --continue"
alias gl="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr)%Creset' --abbrev-commit --date=relative"
alias gb="git branch"
__git_complete gb _git_branch
alias gpl="git pull origin"
alias ga="git add"
__git_complete ga _git_add
alias gap="git add --patch"
alias gcl="git clean -fd"
alias gc="git commit -m"
alias gca="git commit --amend --no-edit"
alias gpu="git push origin"
alias gpom="git push origin main"
alias gd="git diff"
__git_complete gd _git_diff
alias gds="git diff --staged"

repos() {
  gh repo list --limit 10 --json nameWithOwner,url --jq '.[] | "\(.nameWithOwner)\t\(.url)"'
}

# Editor aliases
alias vi=nvim
alias v=nvim
alias vim=nvim
alias vl="nvim --listen /tmp/nvim"
alias vc='nvim $(git diff --name-only HEAD)'


# Claude aliases
alias cco="c -co"
alias cr="c -r"
alias crf="c -rf"
alias chat='codex --yolo'
alias q='codex --yolo'

# zoxide; needs to be at bottom of file if i'm remembering correctly
eval "$(zoxide init bash)"
