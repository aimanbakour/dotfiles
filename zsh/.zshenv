export ZDOTDIR="$HOME/.config/zsh"
. "$HOME/.cargo/env"
export SHELL_SESSIONS_DISABLE=1

[ ! -r "$HOME/.config/uv/shell.sh" ] || . "$HOME/.config/uv/shell.sh"
typeset -U path
