# ABOUTME: Vanilla Zsh configuration with manually managed plugins

# ===== ENVIRONMENT SETUP =====
# Ghostty integration
if [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
  source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi
# Homebrew prefix (aligns with .zprofile)
if [ -z "$HOMEBREW_PREFIX" ]; then
  if [ "$(uname -m)" = "x86_64" ]; then
    HOMEBREW_PREFIX="/usr/local"
  else
    HOMEBREW_PREFIX="/opt/homebrew"
  fi
fi

# ===== BASIC ZSH OPTIONS =====
# Core zsh options that Oh My Zsh was handling
setopt AUTO_CD                 # cd by typing directory name if it's not a command
setopt AUTO_PUSHD              # Make cd push old directory to directory stack
setopt PUSHD_IGNORE_DUPS       # Don't push multiple copies of same dir to stack
setopt PUSHD_SILENT            # Don't print directory stack after pushd/popd
setopt CORRECT                 # Command correction
setopt EXTENDED_GLOB           # Extended globbing
setopt GLOB_DOTS               # Include dotfiles in glob patterns
setopt HIST_EXPIRE_DUPS_FIRST  # Delete duplicates first when HISTFILE size > HISTSIZE
setopt HIST_IGNORE_DUPS        # Don't record duplicate commands
setopt HIST_IGNORE_SPACE       # Don't record commands that start with space
setopt HIST_VERIFY             # Show command with history expansion before running
setopt INC_APPEND_HISTORY      # Save commands to history file immediately
setopt SHARE_HISTORY           # Share history between all sessions

# History configuration
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

# ===== COMPLETIONS =====

fpath+=(~/.zsh/completion)

# Completion system for zsh
autoload -U compinit && compinit
# Completion system for zsh using bash
autoload -U +X bashcompinit && bashcompinit

fpath+=(~/.config/hcloud/completion/zsh)
fpath+=(/Users/harmonbhasin/Documents/hdev)
complete -o nospace -C "$HOMEBREW_PREFIX/bin/terraform" terraform
complete -C "$HOMEBREW_PREFIX/bin/aws_completer" aws

# ===== PLUGIN LOADING =====
# Load zsh-autocomplete first (must be early, before compdef calls)
#source "$HOMEBREW_PREFIX/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh"

# Load other plugins
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
#source "$HOMEBREW_PREFIX/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
zstyle ':completion:*' menu select
setopt AUTO_LIST
setopt AUTO_MENU

# Editor
export EDITOR="nvim"

# Vi mode 
bindkey -v
bindkey '^ ' autosuggest-accept
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^[[3~' delete-char
bindkey -M vicmd '^?' backward-delete-char
bindkey -M vicmd '^H' backward-delete-char
bindkey -M vicmd '^[[3~' delete-char

# ===== ALIASES =====
# Personal aliases
alias vi="nvim"
alias v="nvim"
alias vs="nvim --listen /tmp/nvim"
alias vc='nvim $(git diff --name-only HEAD)'
alias change-ec2="/Users/harmonbhasin/work/securebio/instance_manipulator.sh"
alias check-ec2="/Users/harmonbhasin/work/securebio/check_ec2.sh"
alias start-ec2="/Users/harmonbhasin/work/securebio/start_ec2.sh"
alias stop-ec2="/Users/harmonbhasin/work/securebio/stop_ec2.sh"
alias grab-ec2="/Users/harmonbhasin/work/securebio/grab_ec2.sh"
alias list-ec2="/Users/harmonbhasin/work/securebio/list_harmon_instances.sh"
alias helium='open -a Helium --args --remote-debugging-port=9222'
# Only use the local Claude binary when not on Intel (Rosetta path differs)
if [ "$(uname -m)" != "x86_64" ]; then
  alias c=claude
  alias cco="claude --continue"
  alias cr="claude --resume"
  alias crf="claude --resume --fork-session"
fi
alias d="nvim -c ':ObsidianToday'"
alias llm-conf="cd ~/Library/Application\ Support/io.datasette.llm/"

# Codex
alias q=codex
alias p=pi
chat() {
  codex --dangerously-bypass-approvals-and-sandbox "$@"
}

# Reset source
alias rcenv="source ~/.zshrc"

# Tmux aliases
alias t=tmux
alias ta="tmux attach"
alias tl="tmux ls"

# Git aliases
alias gwa="git worktree add"
alias gwr="git worktree remove"
alias gw="git worktree"
alias gwl="git worktree list"
alias gst="git stash"
alias gstl="git stash list"
alias gha="git stash apply"
alias gs="git status"
alias gundo="git reset --soft HEAD~1"
alias gsh="git show"
alias gr="git restore"
alias grs="git restore --staged"
alias grbc="git rebase --continue"
alias glg="git log --oneline --graph --decorate"
alias gl="git log"
alias gb="git branch"
alias gbla="git log -1 --"
alias gpl="git pull origin"
alias ga="git add"
alias gap="git add --patch"
alias gcl="git clean -fd"
alias gc="git commit -m"
alias gca="git commit --amend --no-edit"
alias gpu="git push origin"
alias gpom="git push origin main"
alias gd="git diff"
alias gds="git diff --staged"

# GNU ls needs --color=auto; BSD ls (macOS) reads CLICOLOR instead
if ls --color=auto -d . >/dev/null 2>&1; then
  alias ls='ls --color=auto'
fi
alias l="ls -lah"
alias x="exit"

# RunPod aliases
alias runpodtouch="runpodctl create pod --gpuType 'NVIDIA RTX A4500' --imageName 'runpod/pytorch:2.8.0-py3.11-cuda12.8.1-cudnn-devel-ubuntu22.04' --ports '22/tcp' --ports '8888/http' --volumeSize 50 --containerDiskSize 30 --volumePath '/workspace' --secureCloud"
alias runpodcp="runpodctl get pod | awk 'NR==2 {print \$1}' | pbcopy && runpodctl get pod"
alias runpodrm="runpodctl remove pod"

# Git alias completions
_gwr() {
  local -a worktrees
  worktrees=(${(f)"$(git worktree list --porcelain 2>/dev/null | awk '/^worktree / {print $2}')"})
  _describe 'worktree' worktrees
}

compdef _gwr gwr
compdef _git gwa

# go to root of project in git dir; https://blog.meain.io/2023/navigating-around-in-shell/
r () {
cd "$(git rev-parse --show-toplevel 2>/dev/null)"
}

# Obsidian sync - open, wait for sync, then close
osync() {
	local sync_time=${1:-10}  # Default 10 seconds, can pass custom time as argument

	echo "Opening Obsidian..."
	open -a Obsidian

	echo "Waiting ${sync_time} seconds for sync..."
	sleep "$sync_time"

	echo "Closing Obsidian..."
	osascript -e 'quit app "Obsidian"'

	echo "Sync complete!"
}

# ===== EXTERNAL INTEGRATIONS =====
# NVM Configuration
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" 
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

# Load all function files
for file in $HOME/dotfiles/zsh/functions/*.zsh; do
  [ -f "$file" ] && source "$file"
done

# Project scaffolds
[ -f "$HOME/dotfiles/scaffolds/sp.sh" ] && source "$HOME/dotfiles/scaffolds/sp.sh"

# Starship prompt if installed
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi

# Source local env file
if [ -f "$HOME/.local/bin/env.zsh" ]; then
  source "$HOME/.local/bin/env.zsh"
fi

# Source env
[ -f ~/.env ] && envsource ~/.env

# Conda initialization
__conda_setup="$('/Users/harmonbhasin/programming/software/miniforge3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/Users/harmonbhasin/programming/software/miniforge3/etc/profile.d/conda.sh" ]; then
        . "/Users/harmonbhasin/programming/software/miniforge3/etc/profile.d/conda.sh"
    else
        export PATH="/Users/harmonbhasin/programming/software/miniforge3/bin:$PATH"
    fi
fi
unset __conda_setup

# Disable conda's auto prompt modification (Starship handles it)
export CONDA_CHANGEPS1=false

# Yazi integration
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Additional PATH exports
export PATH="$HOMEBREW_PREFIX/opt/llvm/bin:$PATH"
export TVM_LIBRARY_PATH=/Users/harmonbhasin/programming/software/tvm/build
export TVM_HOME=/Users/harmonbhasin/programming/software/tvm/build
export PYTHONPATH=$TVM_HOME/python:$PYTHONPATH
export PIP_REQUIRE_VIRTUALENV=false
export PATH="$PATH:/Users/harmonbhasin/.lmstudio/bin"

# Only set Ghostty TERM when Ghostty integration is available and terminfo exists
if [[ -n "$GHOSTTY_RESOURCES_DIR" ]]; then
  if infocmp xterm-ghostty &>/dev/null; then
    export TERM=xterm-ghostty
  else
    # Fall back to xterm-256color if xterm-ghostty terminfo is not installed
    export TERM=xterm-256color
  fi
fi

# Set up fzf key bindings and fuzzy completion (before Atuin so Atuin owns Ctrl+R)
source <(fzf --zsh)
bindkey '^I' expand-or-complete

# Atuin
[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"
eval "$(atuin init zsh)"

# OCaml/Opam
[[ ! -r '/Users/harmonbhasin/.opam/opam-init/init.zsh' ]] || source '/Users/harmonbhasin/.opam/opam-init/init.zsh' > /dev/null 2> /dev/null

# Zoxide
eval "$(zoxide init zsh)"

# GHCup
[ -f "/Users/harmonbhasin/.ghcup/env" ] && . "/Users/harmonbhasin/.ghcup/env"


# Colors
export CLICOLOR=1

# Set up jj key bindings
source <(COMPLETE=zsh jj)

# Ripgrep configuration
#export RIPGREP_CONFIG_PATH="$HOME/dotfiles/.ripgreprc"

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

# pnpm
export PNPM_HOME="/Users/harmonbhasin/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# >>> b2 autocomplete >>>
# This section is managed by b2 . Manual edit may break automated updates.
if [[ -z "$_comps" ]] && [[ -t 0 ]]; then autoload -Uz compinit && compinit -i -D; fi
[ -f /Users/harmonbhasin/.zsh/completion/_b2 ] && source /Users/harmonbhasin/.zsh/completion/_b2

# <<< b2 autocomplete <<<
export PATH="$HOME/.local/bin:$PATH"

# Latch onboarding tools
export PATH="$HOME/.local/bin:$HOME/.claude/local:$PATH"

