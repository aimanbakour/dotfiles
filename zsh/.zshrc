# Better ZSH options
setopt AUTO_CD              # cd by typing directory name
setopt INTERACTIVE_COMMENTS # Allow comments in interactive mode
setopt NO_CASE_GLOB        # Case insensitive globbing
setopt EXTENDED_GLOB       # Extended globbing

# History settings
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt EXTENDED_HISTORY      # Write the history file in the ':start:elapsed;command' format
setopt SHARE_HISTORY         # Share history between all sessions (implies incremental append)
setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicate entries first
setopt HIST_IGNORE_ALL_DUPS  # Delete an old recorded event if a new event is a duplicate
setopt HIST_FIND_NO_DUPS     # Do not display a previously found event
setopt HIST_SAVE_NO_DUPS     # Do not write a duplicate event to the history file
setopt HIST_VERIFY           # Do not execute immediately upon history expansion
setopt HIST_IGNORE_SPACE     # Don't record entries starting with a space

# Aliases
# System commands
alias c='clear'
alias h='history'
alias vim='nvim'
alias tmuxm='tmux new-session -A -s main'
alias ruff80="ruff format --line-length=80"

# Git aliases
alias g='git'
alias gst='git status -sb'
alias glog='git log --graph --pretty=format:"%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset" --abbrev-commit'
alias ga='git add'
alias gcm='git commit -m'
alias gca='git commit --amend --no-edit'  # Amend without changing message
alias gc='git checkout'
alias gp='git push'
alias gl='git pull'
alias gpf='git push --force'
# git commit "update" and push
alias gcp='git commit -am "update" && git push'

# Claude code
alias claude-yolo='claude --dangerously-skip-permissions'

# Kill ports
alias k8000='lsof -ti:8000 | xargs kill -9'
alias k3000='lsof -ti:3000 | xargs kill -9'

# mise (tool & env manager — activate before tool checks below)
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# Better directory listings with eza (modern replacement for ls)
if (( $+commands[eza] )); then
  alias ls='eza --icons --group-directories-first -a'
  alias ll='eza -la --no-user --time-style=+%m/%d-%H:%M'
  alias lt='eza --icons --tree --level=2'
  alias lta='eza --icons --tree --level=2 -a'
fi

# Debian/Ubuntu provide fdfind instead of fd
if (( ! $+commands[fd] && $+commands[fdfind] )); then
  alias fd=fdfind
fi

# Source a plugin from common macOS/Linux/user locations
_try_source() {
  local rel="$1"
  local dirs=(
    /opt/homebrew/share
    /home/linuxbrew/.linuxbrew/share
    /usr/local/share
    /usr/share
    "${XDG_DATA_HOME:-$HOME/.local/share}"
    "${XDG_DATA_HOME:-$HOME/.local/share}/zsh"
    "$HOME/.zsh"
  )
  local d
  for d in "${dirs[@]}"; do
    if [ -r "$d/$rel" ]; then
      source "$d/$rel"
      return 0
    fi
  done
  return 1
}

# Defer non-critical plugin loading until after first prompt
_load_plugins_deferred() {
  _try_source zsh-syntax-highlighting/zsh-syntax-highlighting.zsh || true
  _try_source zsh-autosuggestions/zsh-autosuggestions.zsh || true
  add-zsh-hook -d precmd _load_plugins_deferred
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _load_plugins_deferred

# Set up fzf key bindings and completion (compat with older Debian fzf)
if (( $+commands[fzf] )); then
  _fzf_help=$(fzf --help 2>&1)
  if [[ "$_fzf_help" == *"--zsh"* ]]; then
    source <(fzf --zsh)
  else
    for p in \
      /usr/share/fzf/key-bindings.zsh \
      /usr/share/fzf/shell/key-bindings.zsh \
      /usr/share/doc/fzf/examples/key-bindings.zsh; do
      [ -r "$p" ] && source "$p" && break
    done
    for p in \
      /usr/share/fzf/completion.zsh \
      /usr/share/fzf/shell/completion.zsh \
      /usr/share/doc/fzf/examples/completion.zsh; do
      [ -r "$p" ] && source "$p" && break
    done
  fi

  # Modern boxed UI preset (keep fzf's default colors)
  if [[ "$_fzf_help" == *"--style"* ]]; then
    export FZF_DEFAULT_OPTS="--style=full"
    # Keep Yazi's `Z` (zoxide) in the same rounded boxed style with eza previews
    if (( $+commands[eza] )); then
      export YAZI_ZOXIDE_OPTS="--style=full --preview-window=down,35%,border-rounded --preview='eza --icons --color=always --group-directories-first {2..}'"
    else
      export YAZI_ZOXIDE_OPTS="--style=full --preview-window=down,35%,border-rounded"
    fi
  fi
  unset _fzf_help
fi

# Use fd (faster, respects .gitignore) for fzf file/dir listing.
# Aliases don't reach fzf's subshell, so resolve the real binary name (fdfind on Debian).
_fzf_fd=$(command -v fd || command -v fdfind)
if [ -n "$_fzf_fd" ]; then
  export FZF_DEFAULT_COMMAND="$_fzf_fd --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fzf_fd --type d --hidden --follow --exclude .git"
fi
unset _fzf_fd

# Atuin shell history (after fzf so it owns Ctrl-R; keep Up arrow as plain zsh history)
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh --disable-up-arrow)"
fi

# Initialize zoxide (z command for smart directory jumping)
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# Optimized compinit - rebuild only when missing, fpath changed, or older than 24h
autoload -U compinit
typeset -aU fpath
() {
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local compfile="$cache_dir/.zcompdump"
  local fpathfile="$cache_dir/.zcompdump.fpath"
  mkdir -p "$cache_dir"

  local cur_fpath="${(j.:.)fpath}"
  local rebuild=0

  if [[ ! -s "$compfile" ]]; then
    rebuild=1
  elif [[ ! -s "$fpathfile" ]] || [[ "$(<"$fpathfile")" != "$cur_fpath" ]]; then
    rebuild=1
  elif [[ -n ${compfile}(#qN.mh+24) ]]; then
    rebuild=1
  fi

  if (( rebuild )); then
    compinit -i -d "$compfile"
    print -r -- "$cur_fpath" >| "$fpathfile"
    if command -v zcompile >/dev/null 2>&1; then
      rm -f "$compfile.zwc" 2>/dev/null
      zcompile "$compfile" || true
    fi
  else
    compinit -C -d "$compfile"
  fi
}

# bun completions (after compinit so it doesn't trigger an uncached compinit in $ZDOTDIR)
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Carapace multi-shell completions (bridges zsh/fish/bash/inshellisense for tools without built-in specs)
if (( $+commands[carapace] )); then
  export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
  source <(carapace _carapace zsh)
fi

# fzf-tab plugin if present
_try_source fzf-tab/fzf-tab.plugin.zsh || true

# Completion & fzf-tab styling
zstyle ':completion:*' menu no                                   # let fzf-tab handle menu selection
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"          # colorize file/dir completions
zstyle ':completion:*:descriptions' format '[%d]'                # enable group boundaries so group-order works
zstyle ':completion:*:git:*' group-order 'main commands' 'alias commands' 'external commands'
zstyle ':completion:*:git-checkout:*' sort false                 # keep branch/commit order
zstyle ':fzf-tab:*' show-group none                              # hide noisy multi-line group header wall
zstyle ':fzf-tab:*' prefix ''                                    # drop leading '·' bullet on grouped items
zstyle ':fzf-tab:*' group-colors $'\033[0m'                      # clean monochrome rows instead of rainbow groups
zstyle ':fzf-tab:*' switch-group '<' '>'                         # easier group cycling than F1/F2

# File & directory previews for path-taking commands (supports both native $realpath and carapace $word)
() {
  local dir_cmd='ls -1 "$p"'
  (( $+commands[eza] )) && dir_cmd='eza -1 --icons --color=always "$p"'
  local file_cmd='head -n 200 "$p"'
  if (( $+commands[bat] )); then
    file_cmd='bat --color=always --style=numbers --line-range=:200 "$p"'
  elif (( $+commands[batcat] )); then
    file_cmd='batcat --color=always --style=numbers --line-range=:200 "$p"'
  fi
  local preview="p=\${realpath:-\${word/#\\~/\$HOME}}; [ -e \"\$p\" ] || p=\"\${p% }\"; [ -e \"\$p\" ] || p=\"\${(Q)p}\"; if [ -d \"\$p\" ]; then $dir_cmd; elif [ -f \"\$p\" ]; then $file_cmd; fi"
  zstyle ':fzf-tab:complete:(cd|__zoxide_z|eza|ls|ll|lt|lta|nvim|vim|vi|nano|code|bat|cat|less|more|head|tail|cp|mv|rm|open|rg|fd|yazi|y):*' fzf-preview "$preview"
}

# Check that the function `starship_zle-keymap-select()` is defined.
# xref: https://github.com/starship/starship/issues/3418
if (( $+commands[starship] )); then
  type starship_zle-keymap-select >/dev/null 2>&1 || eval "$(starship init zsh)"
fi

# Editor & keybindings
export EDITOR='nvim'
export VISUAL='nvim'

bindkey -e

# Enable edit-command-line
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Tmux sessionizer
bindkey -s '^f' 'tmux display-popup -w 80% -h 80% -E tmux-sessionizer\n'

# Lazygit
lazygit-widget() {
  zle -I
  lazygit </dev/tty
  zle reset-prompt
}
zle -N lazygit-widget
bindkey '^g' lazygit-widget

# Functions
mkcd() { mkdir -p "$@" && cd "$@"; }

extract() {
  if [ -f "$1" ] ; then
    case "$1" in
      *.tar.bz2|*.tbz2) tar xvjf "$1" ;;
      *.tar.gz|*.tgz) tar xvzf "$1" ;;
      *.tar.xz|*.txz) tar xvJf "$1" ;;
      *.tar.Z) tar xvZf "$1" ;;
      *.tar) tar xvf "$1" ;;
      *.zip) unzip "$1" ;;
      *.rar) unrar x "$1" ;;
      *.7z) 7z x "$1" ;;
      *.gz) gunzip "$1" ;;
      *.bz2) bunzip2 "$1" ;;
      *.xz) unxz "$1" ;;
      *.Z) uncompress "$1" ;;
      *) echo "Cannot extract '$1'" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

function dev() {
    local dir
    dir=$(fd --type d --max-depth 1 . ~/Developer/ | fzf --preview 'eza --icons --tree --level=1 {}')
    [ -n "$dir" ] && z "$dir"
}

function doc() {
    local dir
    dir=$(fd --type d --max-depth 1 . ~/Documents/ | fzf --preview 'eza --icons --tree --level=1 {}')
    [ -n "$dir" ] && z "$dir"
}

function myip() {
    curl -s "https://ipinfo.io/json" | jq '{
        "IP": .ip,
        "City": .city,
        "Region": .region,
        "Country": .country,
        "Location": .loc,
        "Organization": .org
    }' || echo "Unable to retrieve IP information"
}

function netcheck() {
    if ping -c 1 8.8.8.8 &> /dev/null; then
        echo "🌐 Internet is up 🚀"
    else
        echo "🌐 Internet is down 🚫"
    fi
}

function netspeed() {
    curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python -
}

# Yazi
# Rex supports Kitty unicode placeholders (Kgp), but Yazi maps unknown brands to KgpOld
function yazi() {
	if [[ "$TERM_PROGRAM" == "rex" ]]; then
		TERM_PROGRAM=ghostty command yazi "$@"
	else
		command yazi "$@"
	fi
}

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}
